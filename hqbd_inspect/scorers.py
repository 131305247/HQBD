"""Scorers.

* ``harness_scorer``   — upload ``tests/``, run the task verifier, read
                         ``/logs/verifier/reward.txt`` (0/1)
* ``rubric_scorer``    — BLEU-2 for cid006/cid008 and an LLM judge for
                         cid009/cid010 (thresholds match HQBD)

The harness verifier is executed *inside* the sample's container before
Inspect tears it down, so the agent's working tree and the image's own
toolchain are both available.
"""

from __future__ import annotations

import io
import json
import re
import tarfile
from pathlib import Path

from inspect_ai.model import get_model
from inspect_ai.scorer import Score, Scorer, mean, scorer, stderr
from inspect_ai.solver import TaskState
from inspect_ai.util import sandbox

from . import paths
from .metrics import bleu, rouge

BLEU_THRESHOLD = 0.40
JUDGE_THRESHOLD = 0.70

JUDGE_PROMPT = """You are grading a hardware-design answer against a reference answer.

## Question

{question}

## Reference answer

{reference}

## Candidate answer

{candidate}

Score the candidate from 0.0 to 1.0 on technical correctness and completeness.
1.0 means it is fully correct and complete; 0.0 means it is wrong or empty.
Reply with JSON only: {{"score": <number between 0 and 1>, "reason": "<short reason>"}}
"""


def _enabled() -> bool:
    import os

    return os.environ.get("HQBD_ARTIFACTS", "1") != "0"


def _save(state: TaskState, name: str, contents: str | bytes) -> None:
    if not _enabled():
        return
    path = paths.RUNS / state.metadata["split"] / state.metadata["id"] / name
    path.parent.mkdir(parents=True, exist_ok=True)
    if isinstance(contents, bytes):
        path.write_bytes(contents)
    else:
        path.write_text(contents, encoding="utf-8")


def _tar(root: Path) -> bytes:
    buffer = io.BytesIO()
    with tarfile.open(fileobj=buffer, mode="w:gz") as tar:
        for path in sorted(root.rglob("*")):
            if "__pycache__" in path.parts or path.name.endswith(".pyc"):
                continue
            if not (path.is_file() or path.is_symlink()):
                continue
            tar.add(
                path,
                arcname=path.relative_to(root).as_posix(),
                recursive=False,
            )
    return buffer.getvalue()


async def _upload_tests(state: TaskState) -> str:
    verifier = state.metadata.get("verifier") or {}
    root = paths.ROOT / verifier["task_dir"] / verifier["tests"]
    if not root.is_dir():
        raise FileNotFoundError(f"missing verifier material: {root}")
    blob = _tar(root)
    await sandbox().write_file("/tmp/hqbd-tests.tar.gz", blob)
    result = await sandbox().exec(
        [
            "bash",
            "-lc",
            "rm -rf /tests && mkdir -p /tests && "
            "tar -xzf /tmp/hqbd-tests.tar.gz -C /tests && "
            "chmod +x /tests/*.sh 2>/dev/null || true",
        ]
    )
    if not result.success:
        raise RuntimeError(
            "failed to upload verifier: " + (result.stderr or "")[-2000:]
        )
    return root.as_posix()


async def _read_text(path: str) -> str:
    try:
        return await sandbox().read_file(path)
    except Exception:
        return ""


async def _capture_workspace(state: TaskState) -> None:
    workdir = state.metadata.get("workdir") or "/code"
    if state.metadata.get("workspace"):
        command = (
            f"cd {workdir} && "
            "diff -ruN --exclude=rundir --exclude=.cache /opt/hqbd/base . "
            "> /tmp/hqbd-model.patch 2>/dev/null || true"
        )
    else:
        command = (
            f"cd {workdir} && "
            "if git rev-parse --git-dir >/dev/null 2>&1; then "
            "git add -A >/dev/null 2>&1; "
            "git diff --cached --no-ext-diff --no-color "
            "> /tmp/hqbd-model.patch 2>/dev/null; fi; true"
        )
    await sandbox().exec(["bash", "-lc", command])


@scorer(metrics=[mean(), stderr()])
def harness_scorer() -> Scorer:
    async def score(state: TaskState, target) -> Score:
        await _capture_workspace(state)
        await _upload_tests(state)

        workdir = state.metadata.get("workdir") or "/code"
        result = await sandbox().exec(
            [
                "bash",
                "-lc",
                "bash /tests/test.sh > /tmp/hqbd-verify.log 2>&1; "
                "echo $? > /tmp/hqbd-verify.rc",
            ],
            cwd=workdir,
        )
        if not result.success:
            # The wrapper above exits 0; a failure here is the exec itself.
            log = await _read_text("/tmp/hqbd-verify.log")
            return Score(
                value=0.0,
                answer="",
                explanation="verifier exec failed: " + (result.stderr or "")[-2000:],
                metadata={"verify_log": log[-4000:]},
            )

        rc_text = (await _read_text("/tmp/hqbd-verify.rc")).strip()
        return_code = int(rc_text) if rc_text.lstrip("-").isdigit() else -1
        reward_text = (await _read_text("/logs/verifier/reward.txt")).strip()
        try:
            reward = float(reward_text)
        except ValueError:
            reward = 0.0

        log = await _read_text("/tmp/hqbd-verify.log")
        patch = await _read_text("/tmp/hqbd-model.patch")
        if not patch:
            patch = await _read_text("/tmp/model.patch")

        _save(state, "verify.log", log)
        _save(state, "reward.txt", reward_text + "\n")
        if patch:
            _save(state, "model.patch", patch)

        # Preserve the final content of every file the task handed to the
        # solver (HQBD agentic) and every file the model had to produce
        # (non-agentic).  Build artefacts are deliberately not captured.
        for rel in dict.fromkeys(
            list(state.metadata.get("context") or {})
            + list(state.metadata.get("output_files") or [])
        ):
            text = await _read_text(f"{workdir}/{rel}")
            if text:
                _save(state, f"final/{rel}", text)
        if state.metadata.get("extraction"):
            _save(
                state,
                "extraction.json",
                json.dumps(state.metadata["extraction"], indent=2) + "\n",
            )

        explanation = (
            f"reward={reward:g} return_code={return_code}"
            + (f"\n{log[-3000:]}" if log else "")
        )
        return Score(
            value=1.0 if reward >= 1.0 else 0.0,
            answer=reward_text,
            explanation=explanation,
            metadata={
                "reward": reward,
                "return_code": return_code,
                "verify_log": log[-8000:],
            },
        )

    return score


def _parse_judge(text: str) -> float:
    match = re.search(r'"score"\s*:\s*([0-9]*\.?[0-9]+)', text)
    if not match:
        match = re.search(r"\b([01](?:\.\d+)?)\b", text)
    if not match:
        return 0.0
    try:
        value = float(match.group(1))
    except ValueError:
        return 0.0
    return max(0.0, min(1.0, value))


@scorer(metrics=[mean(), stderr()])
def rubric_scorer() -> Scorer:
    async def score(state: TaskState, target) -> Score:
        case_id = str(state.metadata.get("case_id") or "")
        reference = str(state.metadata.get("reference") or target.text)
        candidate = state.output.completion or ""
        question = str(state.metadata.get("prompt") or "")

        _save(state, "completion.txt", candidate)

        if case_id in ("cid009", "cid010"):
            judge = get_model(role="judge", default=state.model)
            prompt = JUDGE_PROMPT.format(
                question=question,
                reference=reference,
                candidate=candidate,
            )
            judged = await judge.generate(prompt)
            raw = judged.completion or ""
            continuous = _parse_judge(raw)
            _save(state, "judge.txt", raw)
            metric = "llm_judge"
            threshold = JUDGE_THRESHOLD
        else:
            continuous = bleu(candidate, reference)
            metric = "bleu2"
            threshold = BLEU_THRESHOLD

        value = 1.0 if continuous >= threshold else 0.0
        return Score(
            value=value,
            answer=candidate,
            explanation=(
                f"{metric}={continuous:.4f} threshold={threshold:.2f} case={case_id}"
            ),
            metadata={
                "metric": metric,
                "score": continuous,
                "threshold": threshold,
                "rouge2": rouge(candidate, reference),
                "case_id": case_id,
            },
        )

    return score


@scorer(metrics=[mean(), stderr()])
def nonagent_scorer() -> Scorer:
    """Dispatch non-agent samples to the harness or rubric scorer by mode."""
    generation = harness_scorer()
    comprehension = rubric_scorer()

    async def score(state: TaskState, target) -> Score:
        if state.metadata.get("mode") == "comprehension":
            return await comprehension(state, target)
        return await generation(state, target)

    return score
