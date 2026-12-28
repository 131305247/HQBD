"""Agent registry for v0.2.3 using official Inspect / inspect-swe agents.

Every built-in agent is assembled from official components:

* ``hqbd``        — ``inspect_ai.agent.react()`` with bash + text_editor
* ``claude-code`` — ``inspect_swe.claude_code()``
* ``codex``       — ``inspect_swe.codex_cli()``
* plus the remaining official ``inspect-swe`` coding agents

The agent factory returns one or more Inspect ``Solver`` objects for the
agentic splits.  Built-ins prepend :func:`hqbd_inspect.solvers.agent_prompt`
and append :func:`hqbd_inspect.solvers.save_trajectory` around the official
agent so HQBD keeps its prompt setup and artifact export.

Third-party agents can be selected with an import spec without editing this
package:

    run_eval.py --agent mypkg.myagent:create_solver
    run_eval.py --agent path/to/agent.py@create_solver --agent-arg timeout=3600

The target is called as ``target(**agent_args)`` and may return a ``Solver``,
an Inspect ``Agent`` (wrapped with ``as_solver``), or a list of either.
"""

from __future__ import annotations

import importlib
import importlib.util
import inspect as pyinspect
import re
import sys
from pathlib import Path
from typing import Any, Callable

from inspect_ai.agent import AgentSubmit, as_solver, is_agent, react
from inspect_ai.model import GenerateInput, ModelOutput
from inspect_ai.solver import Solver
from inspect_ai.tool import bash, text_editor

from . import paths, plugins
from .solvers import agent_prompt, save_trajectory

AgentFactory = Callable[..., Any]

_ANTIGRAVITY_MCP_INSTRUCTIONS = (
    "Use call_mcp_tool with ServerName='tools' for all repository inspection, "
    "shell commands and file edits (ToolName='bash' or 'text_editor'). "
    "Always pass Arguments as a JSON object matching the tool schema, never as "
    "a JSON-encoded string; for bash use {\"command\": \"...\"} and for "
    "text_editor use {\"command\": \"view\", \"path\": \"...\"} or the "
    "appropriate text_editor action. Use view_file only for attachment:// "
    "references in tool descriptions, never for repository files."
)


def _patch_unsigned_thinking_blocks() -> None:
    """Let the Anthropic bridge replay reasoning blocks without signatures.

    The configured gateway returns reasoning as a redacted summary with an
    empty signature.  ``deepseek-harness`` drops that empty signature when it
    sends the conversation back, while Inspect's Anthropic content-block
    validator requires one.  Convert only those unsigned thinking blocks to
    text before validation so the agent can continue its tool loop.
    """
    import inspect_ai.agent._bridge.anthropic_api_impl as anthropic_impl

    if getattr(anthropic_impl, "_hqbd_unsigned_thinking_patch", False):
        return
    original = anthropic_impl.messages_from_anthropic_input

    async def messages_from_anthropic_input_compat(input: Any, tools: Any) -> Any:
        fixed = []
        for param in input:
            if (
                isinstance(param, dict)
                and param.get("role") == "assistant"
                and isinstance(param.get("content"), list)
            ):
                content = []
                changed = False
                for block in param["content"]:
                    if (
                        isinstance(block, dict)
                        and block.get("type") == "thinking"
                        and not block.get("signature")
                    ):
                        text = block.get("thinking", "")
                        if text:
                            content.append({"type": "text", "text": text})
                        changed = True
                    else:
                        content.append(block)
                if changed:
                    param = {**param, "content": content}
            fixed.append(param)
        return await original(fixed, tools)

    anthropic_impl.messages_from_anthropic_input = (
        messages_from_anthropic_input_compat
    )
    anthropic_impl._hqbd_unsigned_thinking_patch = True


def _antigravity_filter(user_filter: Any = None) -> Any:
    """Give the bridged MCP dispatcher's ``Arguments`` a concrete schema.

    The SDK advertises ``call_mcp_tool.Arguments`` with a null JSON type, and
    the evaluation model then tends to emit it as a JSON-encoded string; the
    SDK requires an object and aborts on the malformed tool call.
    """

    async def filter_fn(
        model: Any,
        messages: Any,
        tools: Any,
        tool_choice: Any,
        config: Any,
    ) -> Any:
        changed = False
        if user_filter is not None:
            result = await user_filter(
                model, messages, tools, tool_choice, config
            )
            if isinstance(result, ModelOutput):
                return result
            if result is not None:
                messages = result.input
                tools = result.tools
                tool_choice = result.tool_choice
                config = result.config
                changed = True

        updated = []
        for tool in tools:
            if tool.name == "call_mcp_tool":
                tool = tool.model_copy(deep=True)
                prop = tool.parameters.properties.get("Arguments")
                if prop is not None and prop.type is None:
                    prop.type = "object"
                    prop.description = (
                        "A JSON object containing the arguments for the selected "
                        "MCP tool, for example {\"command\": \"ls -la\"} for "
                        "bash or {\"command\": \"view\", \"path\": "
                        "\"/code/file.sv\"} for text_editor. Pass an object, "
                        "not a JSON-encoded string."
                    )
                    changed = True
            updated.append(tool)

        if changed:
            return GenerateInput(
                input=messages,
                tools=updated,
                tool_choice=tool_choice,
                config=config,
            )
        return None

    return filter_fn


def _patch_antigravity_reasoning_blocks() -> None:
    """Keep unsigned gateway reasoning summaries when bridging Antigravity.

    The configured Anthropic-compatible gateway returns reasoning as a
    ``thinking`` block with a summary and an empty signature.  The Google
    bridge only serializes redacted reasoning blocks whose ``reasoning`` text
    is non-empty, so summary-only blocks were dropped before the next request.
    The gateway then rejects the conversation with ``reasoning_content in the
    thinking mode must be passed back``.  Preserve those summary blocks as
    ``<think>`` text parts on responses with tool calls and reconstruct them
    when the Antigravity harness sends the history back.
    """

    import inspect_ai.agent._bridge.google_api_impl as google_impl
    from inspect_ai.model._reasoning import (
        parse_content_with_reasoning,
        reasoning_to_think_tag,
    )
    from inspect_ai.model import ContentReasoning

    if getattr(google_impl, "_hqbd_antigravity_reasoning_patch", False):
        return

    original_response = google_impl.gemini_response_from_output

    def gemini_response_compat(output, model_name):
        response = original_response(output, model_name)
        candidates = []
        if isinstance(output.message.content, list):
            for content in output.message.content:
                if (
                    isinstance(content, ContentReasoning)
                    and content.redacted
                    and (content.reasoning or content.summary)
                ):
                    candidates.append(content)
        if output.message.tool_calls and candidates:
            for candidate in response.get("candidates", []):
                parts = candidate.get("content", {}).get("parts", [])
                has_think = any(
                    isinstance(part, dict)
                    and isinstance(part.get("text"), str)
                    and "<think" in part["text"]
                    for part in parts
                )
                if has_think:
                    continue
                tag = reasoning_to_think_tag(candidates[-1])
                position = next(
                    (
                        i
                        for i, part in enumerate(parts)
                        if isinstance(part, dict)
                        and ("functionCall" in part or "function_call" in part)
                    ),
                    0,
                )
                parts.insert(position, {"text": tag})
        return response

    google_impl.gemini_response_from_output = gemini_response_compat

    original_extract = google_impl._extract_model_parts

    def extract_model_parts_compat(parts, handed=None):
        content, tool_calls = original_extract(parts, handed)
        has_reasoning = bool(
            content
            and any(isinstance(item, ContentReasoning) for item in content)
        )
        if tool_calls and not has_reasoning:
            for part in parts:
                if not isinstance(part, dict) or not isinstance(part.get("text"), str):
                    continue
                _, capsule = parse_content_with_reasoning(part["text"])
                if capsule is not None and (capsule.reasoning or capsule.summary):
                    content = [
                        ContentReasoning(
                            reasoning=capsule.reasoning,
                            signature=capsule.signature,
                            redacted=capsule.redacted,
                            summary=capsule.summary,
                            internal=capsule.internal,
                        )
                    ] + list(content or [])
                    break
        return content, tool_calls

    google_impl._extract_model_parts = extract_model_parts_compat
    google_impl._hqbd_antigravity_reasoning_patch = True


def _antigravity_system_prompt(prompt: str | None) -> str:
    if prompt:
        return f"{prompt}\n\n{_ANTIGRAVITY_MCP_INSTRUCTIONS}"
    return _ANTIGRAVITY_MCP_INSTRUCTIONS

AGENT_DESCRIPTIONS: dict[str, str] = {
    "hqbd": "official react() agent (bash + text_editor + submit, no budgets)",
    "claude-code": "official inspect-swe claude_code() CLI agent",
    "codex": "official inspect-swe codex_cli() CLI agent",
    "gemini-cli": "official inspect-swe gemini_cli() CLI agent",
    "deepseek-harness": "official inspect-swe deepseek_harness() CLI agent",
    "kimi-code": "official inspect-swe kimi_code() CLI agent",
    "opencode": "official inspect-swe opencode() CLI agent",
    "mini-swe-agent": "official inspect-swe mini_swe_agent() CLI agent",
    "pi": "official inspect-swe pi() CLI agent",
    "antigravity": "official inspect-swe antigravity() CLI agent",
}

#: Which built-in agents accept MCP servers / Inspect skills.
AGENT_CAPABILITIES: dict[str, dict[str, bool]] = {
    "hqbd": {"mcp": True, "skills": True},
    "claude-code": {"mcp": True, "skills": True},
    "codex": {"mcp": True, "skills": True},
    "gemini-cli": {"mcp": True, "skills": True},
    "deepseek-harness": {"mcp": True, "skills": True},
    "kimi-code": {"mcp": True, "skills": True},
    "opencode": {"mcp": True, "skills": True},
    "mini-swe-agent": {"mcp": False, "skills": False},
    "pi": {"mcp": False, "skills": True},
    "antigravity": {"mcp": True, "skills": False},
}


def _hqbd_agent(**kwargs: Any) -> list[Solver]:
    extra_tools = list(kwargs.pop("extra_tools", []) or [])
    options: dict[str, Any] = {
        "prompt": None,
        "tools": [bash(timeout=600), text_editor()],
        "attempts": 1,
        "submit": AgentSubmit(answer_only=True, keep_in_messages=True),
        "truncation": "disabled",
    }
    options.update(kwargs)
    if extra_tools:
        options["tools"] = [*options["tools"], *extra_tools]
    return [
        agent_prompt("react"),
        as_solver(react(**options)),
        save_trajectory(),
    ]


def _cli_agent(function_name: str, **kwargs: Any) -> list[Solver]:
    """Wrap an official ``inspect_swe`` agent with HQBD prompt/artifacts."""
    import inspect_swe

    factory = getattr(inspect_swe, function_name)
    return [
        agent_prompt("cli"),
        as_solver(factory(**kwargs)),
        save_trajectory(),
    ]


def _claude_code_agent(**kwargs: Any) -> list[Solver]:
    options: dict[str, Any] = {
        "attempts": 1,
        "version": "auto",
        "permission_mode": "bypassPermissions",
        "disallowed_tools": ["WebSearch", "WebFetch"],
    }
    options.update(kwargs)
    return _cli_agent("claude_code", **options)


def _codex_agent(**kwargs: Any) -> list[Solver]:
    options: dict[str, Any] = {
        "attempts": 1,
        "version": "auto",
        "web_search": "disabled",
        "sandbox_mode": "danger-full-access",
        "approval_policy": "never",
        "home_dir": "/tmp/hqbd-codex",
    }
    options.update(kwargs)
    return _cli_agent("codex_cli", **options)


def _gemini_cli_agent(**kwargs: Any) -> list[Solver]:
    options: dict[str, Any] = {"attempts": 1, "web_search": False}
    options.update(kwargs)
    return _cli_agent("gemini_cli", **options)


def _deepseek_harness_agent(**kwargs: Any) -> list[Solver]:
    _patch_unsigned_thinking_blocks()
    options: dict[str, Any] = {"attempts": 1}
    options.update(kwargs)
    return _cli_agent("deepseek_harness", **options)


def _kimi_code_agent(**kwargs: Any) -> list[Solver]:
    options: dict[str, Any] = {"attempts": 1}
    options.update(kwargs)
    return _cli_agent("kimi_code", **options)


def _opencode_agent(**kwargs: Any) -> list[Solver]:
    options: dict[str, Any] = {"attempts": 1}
    options.update(kwargs)
    return _cli_agent("opencode", **options)


def _mini_swe_agent(**kwargs: Any) -> list[Solver]:
    options: dict[str, Any] = {"attempts": 1}
    options.update(kwargs)
    return _cli_agent("mini_swe_agent", **options)


def _pi_agent(**kwargs: Any) -> list[Solver]:
    options: dict[str, Any] = {"attempts": 1}
    options.update(kwargs)
    return _cli_agent("pi", **options)


def _antigravity_agent(**kwargs: Any) -> list[Solver]:
    _patch_antigravity_reasoning_blocks()
    user_filter = kwargs.pop("filter", None)
    user_prompt = kwargs.pop("system_prompt", None)
    options: dict[str, Any] = {
        "bridged_tools": [bash(timeout=600), text_editor()],
        "system_prompt": _antigravity_system_prompt(user_prompt),
        "filter": _antigravity_filter(user_filter),
    }
    options.update(kwargs)
    return _cli_agent("antigravity", **options)


AGENTS: dict[str, AgentFactory] = {
    "hqbd": _hqbd_agent,
    "claude-code": _claude_code_agent,
    "codex": _codex_agent,
    "gemini-cli": _gemini_cli_agent,
    "deepseek-harness": _deepseek_harness_agent,
    "kimi-code": _kimi_code_agent,
    "opencode": _opencode_agent,
    "mini-swe-agent": _mini_swe_agent,
    "pi": _pi_agent,
    "antigravity": _antigravity_agent,
}


def parse_agent_args(items: list[str] | None) -> dict[str, Any]:
    """Parse repeatable ``KEY=VALUE`` arguments into a kwargs dictionary."""
    parsed: dict[str, Any] = {}
    for item in items or []:
        if "=" not in item:
            raise ValueError(f"agent argument must be KEY=VALUE, got {item!r}")
        key, raw = item.split("=", 1)
        key = key.strip().replace("-", "_")
        if not key:
            raise ValueError(f"empty agent argument key in {item!r}")
        value: Any
        lowered = raw.lower()
        if lowered in ("true", "false"):
            value = lowered == "true"
        elif re.fullmatch(r"-?\d+", raw):
            value = int(raw)
        elif re.fullmatch(r"-?\d*\.\d+", raw):
            value = float(raw)
        elif lowered in ("none", "null") and raw == lowered:
            value = None
        else:
            value = raw
        parsed[key] = value
    return parsed


def _load_target(spec: str) -> AgentFactory:
    """Load ``module:attr`` or ``file.py@attr``."""
    if "@" in spec:
        file_part, _, attr = spec.rpartition("@")
        raw_path = Path(file_part).expanduser()
        path = raw_path.resolve()
        if not path.is_file() and not raw_path.is_absolute():
            candidate = (paths.ROOT / raw_path).resolve()
            if candidate.is_file():
                path = candidate
        if not path.is_file():
            raise FileNotFoundError(f"agent file not found: {path}")
        module_name = f"_hqbd_custom_agent_{abs(hash(str(path)))}"
        module_spec = importlib.util.spec_from_file_location(module_name, path)
        if module_spec is None or module_spec.loader is None:
            raise ImportError(f"cannot load agent module from {path}")
        module = importlib.util.module_from_spec(module_spec)
        sys.modules[module_name] = module
        module_spec.loader.exec_module(module)
    elif ":" in spec:
        module_name, _, attr = spec.rpartition(":")
        module = importlib.import_module(module_name)
    else:
        raise ValueError(
            f"unknown agent {spec!r}; use one of {sorted(AGENTS)} or "
            "module.path:factory / file.py@factory"
        )

    target: Any = module
    for part in attr.split("."):
        try:
            target = getattr(target, part)
        except AttributeError as exc:
            raise AttributeError(
                f"agent target {attr!r} not found in {module.__name__}"
            ) from exc
    if not callable(target):
        raise TypeError(f"agent target {spec!r} is not callable")
    return target


def _normalize_solvers(result: Any) -> list[Solver]:
    if isinstance(result, (list, tuple)):
        solvers: list[Solver] = []
        for item in result:
            solvers.extend(_normalize_solvers(item))
        return solvers
    if is_agent(result):
        return [as_solver(result)]
    if callable(result):
        return [result]
    raise TypeError(
        "agent factory must return a Solver, Agent, or list of them; "
        f"got {type(result).__name__}"
    )


def _accepts_kwarg(target: Callable[..., Any], name: str) -> bool:
    try:
        signature = pyinspect.signature(target)
    except (TypeError, ValueError):
        return False
    if name in signature.parameters:
        return True
    return any(
        parameter.kind == pyinspect.Parameter.VAR_KEYWORD
        for parameter in signature.parameters.values()
    )


def _create_configured_agent(
    config: dict[str, Any], cli_args: dict[str, Any]
) -> list[Solver]:
    args = dict(config.get("args") or {})
    args.update(cli_args)
    mcp_configs = [plugins.load_mcp_config(name) for name in config["mcp"]]
    skill_configs = [plugins.load_skill_config(name) for name in config["skills"]]

    if config["type"] == "builtin":
        builtin = config["builtin"]
        if builtin not in AGENTS:
            raise ValueError(
                f"unknown builtin agent {builtin!r}; choose one of {sorted(AGENTS)}"
            )
        capabilities = AGENT_CAPABILITIES.get(
            builtin, {"mcp": False, "skills": False}
        )
        if mcp_configs and not capabilities.get("mcp"):
            raise ValueError(
                f"agent {config['name']!r} (builtin {builtin!r}) does not support MCP servers"
            )
        if skill_configs and not capabilities.get("skills"):
            raise ValueError(
                f"agent {config['name']!r} (builtin {builtin!r}) does not support skills"
            )
        if builtin == "hqbd":
            extra_tools: list[Any] = list(args.pop("extra_tools", []) or [])
            if mcp_configs:
                extra_tools.extend(
                    plugins.mcp_tool_source(item) for item in mcp_configs
                )
            if skill_configs:
                extra_tools.append(plugins.skill_tool(skill_configs))
            if extra_tools:
                args["extra_tools"] = extra_tools
        else:
            if mcp_configs:
                args["mcp_servers"] = [
                    plugins.mcp_server_config(item) for item in mcp_configs
                ]
            if skill_configs:
                args["skills"] = [
                    plugins.skill_spec(item) for item in skill_configs
                ]
        result = AGENTS[builtin](**args)
        return _normalize_solvers(result)

    target = _load_target(config["factory"])
    if mcp_configs:
        if not _accepts_kwarg(target, "mcp_servers"):
            raise ValueError(
                f"custom agent factory {config['factory']!r} does not accept "
                "mcp_servers=; add that parameter or remove mcp: from the config"
            )
        args["mcp_servers"] = [
            plugins.mcp_server_config(item) for item in mcp_configs
        ]
    if skill_configs:
        if not _accepts_kwarg(target, "skills"):
            raise ValueError(
                f"custom agent factory {config['factory']!r} does not accept "
                "skills=; add that parameter or remove skills: from the config"
            )
        args["skills"] = [plugins.skill_spec(item) for item in skill_configs]
    return _normalize_solvers(target(**args))


def create_agent_solvers(
    agent: str = "hqbd", agent_args: dict[str, Any] | None = None
) -> list[Solver]:
    """Build the solver list for a configured or ad-hoc custom agent."""
    args = dict(agent_args or {})
    if paths.CONFIG_AGENTS.is_dir():
        if plugins.agent_config_exists(agent):
            config = plugins.load_agent_config(agent)
            return _create_configured_agent(config, args)
        if ":" in agent or "@" in agent:
            return _normalize_solvers(_load_target(agent)(**args))
        configured = sorted(plugins.agent_configs())
        raise ValueError(
            f"unknown agent {agent!r}; configured agents: {', '.join(configured)}"
        )
    if agent in AGENTS:
        return _normalize_solvers(AGENTS[agent](**args))
    return _normalize_solvers(_load_target(agent)(**args))


def list_agents() -> list[tuple[str, str]]:
    if paths.CONFIG_AGENTS.is_dir():
        result: list[tuple[str, str]] = []
        for name, config in plugins.agent_configs().items():
            description = config["description"]
            if not description and config["type"] == "builtin":
                description = AGENT_DESCRIPTIONS.get(config["builtin"], "")
            result.append((name, description or ""))
        return result
    return [(name, AGENT_DESCRIPTIONS[name]) for name in AGENTS]


def list_agent_details() -> list[dict[str, Any]]:
    """Summarize configured agents for ``qbd agents``."""
    rows: list[dict[str, Any]] = []
    if paths.CONFIG_AGENTS.is_dir():
        for name, config in plugins.agent_configs().items():
            if config["type"] == "builtin":
                source = f"builtin:{config['builtin']}"
                capabilities = AGENT_CAPABILITIES.get(
                    config["builtin"], {"mcp": False, "skills": False}
                )
            else:
                source = f"custom:{config['factory']}"
                capabilities = {"mcp": True, "skills": True}
            description = config["description"]
            if not description and config["type"] == "builtin":
                description = AGENT_DESCRIPTIONS.get(config["builtin"], "")
            rows.append(
                {
                    "name": name,
                    "source": source,
                    "description": description,
                    "mcp": config["mcp"],
                    "skills": config["skills"],
                    "mcp_supported": bool(capabilities.get("mcp")),
                    "skills_supported": bool(capabilities.get("skills")),
                    "path": config["path"],
                }
            )
        return rows
    for name, description in AGENT_DESCRIPTIONS.items():
        capabilities = AGENT_CAPABILITIES.get(name, {"mcp": False, "skills": False})
        rows.append(
            {
                "name": name,
                "source": f"builtin:{name}",
                "description": description,
                "mcp": [],
                "skills": [],
                "mcp_supported": bool(capabilities.get("mcp")),
                "skills_supported": bool(capabilities.get("skills")),
                "path": None,
            }
        )
    return rows


def agent_available(name: str) -> bool:
    if paths.CONFIG_AGENTS.is_dir():
        return plugins.agent_config_exists(name)
    return name in AGENTS


def validate_agent_configs() -> list[str]:
    """Validate per-item agent / MCP / skill config files."""
    errors = plugins.validate_plugin_configs()
    if not paths.CONFIG_AGENTS.is_dir():
        return errors
    for path in sorted(paths.CONFIG_AGENTS.iterdir()):
        if (
            not path.is_file()
            or path.name.startswith(("_", "."))
            or path.suffix.lower() not in (".yaml", ".yml")
        ):
            continue
        name = path.stem
        try:
            config = plugins.load_agent_config(name)
        except Exception:  # already reported by plugins.validate_plugin_configs
            continue
        if config["type"] == "builtin":
            builtin = config["builtin"]
            if builtin not in AGENTS:
                errors.append(
                    f"{path}: unknown builtin agent {builtin!r}; "
                    f"choose one of {sorted(AGENTS)}"
                )
                continue
            capabilities = AGENT_CAPABILITIES.get(
                builtin, {"mcp": False, "skills": False}
            )
            if config["mcp"] and not capabilities.get("mcp"):
                errors.append(
                    f"{path}: builtin agent {builtin!r} does not support MCP servers"
                )
            if config["skills"] and not capabilities.get("skills"):
                errors.append(
                    f"{path}: builtin agent {builtin!r} does not support skills"
                )
        else:
            factory = config["factory"]
            if ":" not in factory and "@" not in factory:
                errors.append(
                    f"{path}: factory must be module:attr or file.py@attr "
                    f"(got {factory!r})"
                )
    return errors
