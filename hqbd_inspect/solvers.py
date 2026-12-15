"""Inspect solvers for the three execution modes.

* agent          — bash + text_editor ReAct loop, terminates on ``submit``
* nonagent       — one model call, the returned file contents are written back
* comprehension  — one model call, the answer is scored by a rubric/judge

No evaluation budgets are installed: message_limit, token_limit, time_limit
and working_limit are all left at their Inspect defaults (unlimited).
"""

from __future__ import annotations

import json
import os
import re
from pathlib import Path

from inspect_ai.model import ChatMessageSystem, ChatMessageTool, ChatMessageUser, execute_tools
from inspect_ai.solver import Generate, Solver, TaskState, solver
from inspect_ai.tool import Tool, ToolResult, bash, text_editor, tool
from inspect_ai.util import sandbox

from . import paths

AGENT_SYSTEM = (
    "You are an expert hardware engineer working inside a Linux sandbox. You "
    "have a bash tool and a text_editor tool. Inspect the repository, find the "
    "root cause, and make the minimal fix directly in the working tree. Read "
    "files before editing them. Do not only describe the fix: apply it. When "
    "the fix is in place, call the submit tool with a one-line summary."
)

NONAGENT_SYSTEM = (
    "You are an expert hardware design engineer. You have no tools and cannot "
    "run commands or inspect files. Solve the task from the information given "
    "and return the requested file content exactly."
)

COMPREHENSION_SYSTEM = (
    "You are an expert hardware design and verification engineer. Answer the "
    "question directly, completely, and in the same technical style as the "
    "reference material."
)

FENCE = re.compile(r"```([A-Za-z0-9_+.-]*)[ \t]*\r?\n(.*?)```", re.S)
FILE_BLOCK = re.compile(
    r"^[ \t]*(?:#{2,4}|//)[ \t]*FILE:[ \t]*`?([^`\s]+)`?[ \t]*\r?\n+"
    r"```[^\n]*\r?\n(.*?)```",
    re.S | re.M | re.I,
)
BOLD_FILE_BLOCK = re.compile(
    r"^[ \t]*\*\*FILE:\*\*[ \t]*`?([^`\s]+)`?[ \t]*\r?\n+"
    r"```[^\n]*\r?\n(.*?)```",
    re.S | re.M | re.I,
)


def _artifacts_enabled() -> bool:
    return os.environ.get("HQBD_ARTIFACTS", "1") != "0"


def _save_artifact(state: TaskState, name: str, contents: str) -> Path:
    path = paths.RUNS / state.metadata["split"] / state.metadata["id"] / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(contents, encoding="utf-8")
    return path


def _context_text(context: dict[str, str]) -> str:
    if not context:
        return ""
    parts: list[str] = []
    for name, contents in context.items():
        lang = (
            "systemverilog"
            if name.endswith((".sv", ".svh"))
            else "verilog"
            if name.endswith((".v", ".vh"))
            else "text"
        )
        parts.append(f"### FILE: {name}\n```{lang}\n{contents}\n```")
    return "\n\n".join(parts)


def _looks_like_patch(text: str) -> bool:
    head = "\n".join(text.lstrip().splitlines()[:4])
    return ("diff --git" in head or "--- a/" in head) and "@@" in text


def _extract_file_blocks(completion: str) -> dict[str, str]:
    files: dict[str, str] = {}
    for pattern in (FILE_BLOCK, BOLD_FILE_BLOCK):
        for name, body in pattern.findall(completion):
            name = name.strip().strip("`")
            if name and name not in files:
                files[name] = body.strip() + "\n"
    return files


def _extract_positional(completion: str, output_files: list[str]) -> dict[str, str]:
    blocks = [body for _, body in FENCE.findall(completion)]
    if not blocks:
        return {}
    if len(output_files) == 1:
        # Prefer a block that defines the requested module, else the largest.
        stem = Path(output_files[0]).stem
        ranked = sorted(
            blocks,
            key=lambda body: (
                bool(re.search(rf"\bmodule\s+{re.escape(stem)}\b", body)),
                "endmodule" in body,
                len(body),
            ),
            reverse=True,
        )
        return {output_files[0]: ranked[0].strip() + "\n"}
    result: dict[str, str] = {}
    for name, body in zip(output_files, blocks):
        result[name] = body.strip() + "\n"
    return result


@solver
def reset_workspace() -> Solver:
    """Reset a bind-mounted heavy workspace to its read-only base copy."""

    async def solve(state: TaskState, generate: Generate) -> TaskState:
        if not state.metadata.get("workspace"):
            return state
        result = await sandbox().exec(
            [
                "bash",
                "-lc",
                "find /code -mindepth 1 -maxdepth 1 -exec rm -rf {} + "
                "&& cp -a /opt/hqbd/base/. /code/",
            ],
            timeout=900,
        )
        if not result.success:
            raise RuntimeError(
                "heavy workspace reset failed: " + (result.stderr or "")[-1000:]
            )
        return state

    return solve


@solver
def agent_prompt() -> Solver:
    """System + user messages for the tool-using agent."""

    async def solve(state: TaskState, generate: Generate) -> TaskState:
        workdir = state.metadata["workdir"]
        user = state.metadata.get("prompt") or ""
        user += (
            f"\n\n## Environment\n\n"
            f"The repository is at `{workdir}`; all bash commands start there. "
            "Use bash to read/search/run commands and text_editor to inspect "
            "and edit files. Before implementing a module, check the "
            "repository's public tests, documentation and existing modules "
            "for its interface conventions. Work only inside the repository. "
            "When the fix is in place, call submit with a short summary."
        )
        state.messages = [
            ChatMessageSystem(content=AGENT_SYSTEM),
            ChatMessageUser(content=user),
        ]
        if _artifacts_enabled():
            _save_artifact(
                state,
                "prompt.txt",
                f"SYSTEM:\n{AGENT_SYSTEM}\n\nUSER:\n{user}\n",
            )
        return state

    return solve


CONTINUE_MESSAGE = "Please proceed to the next step using your best judgement."


@tool(name="submit")
def submit_tool() -> Tool:
    """Submit the completed work and finish the task."""

    async def execute(answer: str) -> ToolResult:
        """Submit the completed work and finish the task.

        Args:
          answer: One-line summary of what you changed.
        """
        return answer

    return execute


def _trajectory(state: TaskState) -> str:
    """Render the message history as compact, inspection-friendly text."""
    lines: list[str] = []
    for index, message in enumerate(state.messages):
        content = message.text
        if len(content) > 4000:
            content = content[:4000] + f"\n...[truncated {len(content) - 4000} chars]"
        if message.role == "assistant":
            calls = ", ".join(
                f"{call.function}({json.dumps(call.arguments)[:500]})"
                for call in (message.tool_calls or [])
            )
            lines.append(f"[{index}] assistant {calls}\n{content}")
        elif message.role == "tool":
            lines.append(f"[{index}] tool {getattr(message, 'function', '')}\n{content}")
        else:
            lines.append(f"[{index}] {message.role}\n{content}")
    return "\n\n".join(lines) + "\n"


@solver
def agent_loop() -> Solver:
    """ReAct loop with no message, token, time or working limits.

    ``inspect_ai.solver.basic_agent`` installs a default ``message_limit`` of
    50 whenever the task has neither a message nor a token limit, which cuts
    real coding trajectories short.  This loop is equivalent but leaves every
    budget unset, and it does not re-score mid-run on ``submit`` (a mid-run
    harness verifier would mutate the agent's working tree).
    """

    async def solve(state: TaskState, generate: Generate) -> TaskState:
        state.tools = [bash(timeout=600), text_editor(), submit_tool()]

        while True:
            # One model call with tools available; tool calls are resolved
            # below so the loop (and the budget) is entirely under our control.
            state = await generate(state, tool_calls="none")

            if state.output.stop_reason == "model_length":
                # Context window exceeded: retrying cannot help.
                break

            if not state.output.message.tool_calls:
                state.messages.append(ChatMessageUser(content=CONTINUE_MESSAGE))
                continue

            results, _ = await execute_tools([state.output.message], state.tools)
            state.messages.extend(results)

            answer = next(
                (
                    result.text
                    for result in results
                    if isinstance(result, ChatMessageTool) and result.function == "submit"
                ),
                None,
            )
            if answer is not None:
                state.output.completion = answer
                break

        if _artifacts_enabled():
            _save_artifact(state, "trajectory.txt", _trajectory(state))
        return state

    return solve


@solver
def nonagent_solve() -> Solver:
    """One model call, no tools; write the returned file(s) into the workdir."""

    async def solve(state: TaskState, generate: Generate) -> TaskState:
        workdir = state.metadata["workdir"]
        output_files = list(state.metadata.get("output_files") or [])
        user = state.metadata.get("prompt") or ""
        context = _context_text(state.metadata.get("context") or {})
        if context:
            user += "\n\n## Initial files\n\n" + context
        user += (
            "\n\n## Output format\n\n"
            "You have no tools. Return the complete final content of every "
            "requested file. Use this exact shape for each file and nothing "
            "else:\n\n"
            "### FILE: <relative/path>\n"
            "```systemverilog\n"
            "<complete file content>\n"
            "```\n\n"
            "Requested files: " + ", ".join(f"`{name}`" for name in output_files)
        )
        state.messages = [
            ChatMessageSystem(content=NONAGENT_SYSTEM),
            ChatMessageUser(content=user),
        ]
        state = await generate(
            state, tool_calls="none", max_tokens=paths.MAX_OUTPUT_TOKENS
        )

        completion = state.output.completion or ""
        if _artifacts_enabled():
            _save_artifact(
                state,
                "prompt.txt",
                f"SYSTEM:\n{NONAGENT_SYSTEM}\n\nUSER:\n{user}\n",
            )
            _save_artifact(state, "completion.txt", completion)

        if _looks_like_patch(completion):
            await sandbox().write_file("/tmp/model.patch", completion)
            result = await sandbox().exec(
                [
                    "bash",
                    "-lc",
                    f"cd {workdir} && git apply --whitespace=nowarn /tmp/model.patch",
                ]
            )
            if not result.success:
                result = await sandbox().exec(
                    ["bash", "-lc", f"cd {workdir} && patch -p1 < /tmp/model.patch"]
                )
            extraction = {
                "mode": "patch",
                "applied": result.success,
                "stderr": (result.stderr or "")[-2000:],
            }
        else:
            blocks = _extract_file_blocks(completion)
            for name in output_files:
                if name not in blocks:
                    positional = _extract_positional(completion, [name])
                    if positional:
                        blocks.update(positional)
                    break
            written: list[str] = []
            missing: list[str] = []
            for name in output_files:
                body = blocks.get(name)
                if body is None:
                    missing.append(name)
                    continue
                await sandbox().write_file(f"{workdir}/{name}", body)
                written.append(name)
                if _artifacts_enabled():
                    _save_artifact(state, f"output/{name}", body)
            extraction = {
                "mode": "files",
                "written": written,
                "missing": missing,
                "blocks": sorted(blocks),
            }

        if _artifacts_enabled():
            _save_artifact(
                state, "extraction.json", json.dumps(extraction, indent=2) + "\n"
            )
        state.metadata["extraction"] = extraction
        return state

    return solve


@solver
def comprehension_solve() -> Solver:
    """One model call for a free-form comprehension question."""

    async def solve(state: TaskState, generate: Generate) -> TaskState:
        user = state.metadata.get("prompt") or ""
        context = _context_text(state.metadata.get("context") or {})
        if context:
            user += "\n\n## Reference files\n\n" + context
        user += "\n\nAnswer the question directly and completely."
        state.messages = [
            ChatMessageSystem(content=COMPREHENSION_SYSTEM),
            ChatMessageUser(content=user),
        ]
        state = await generate(
            state, tool_calls="none", max_tokens=paths.MAX_OUTPUT_TOKENS
        )
        if _artifacts_enabled():
            _save_artifact(
                state,
                "prompt.txt",
                f"SYSTEM:\n{COMPREHENSION_SYSTEM}\n\nUSER:\n{user}\n",
            )
            _save_artifact(state, "completion.txt", state.output.completion or "")
        return state

    return solve
