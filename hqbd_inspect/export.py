"""Export per-sample reasoning text and token statistics from ``.eval`` logs."""

from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from inspect_ai.log import EvalLog, read_eval_log

from . import paths

TOKEN_FIELDS = (
    "input_tokens",
    "output_tokens",
    "total_tokens",
    "input_tokens_cache_read",
    "input_tokens_cache_write",
    "reasoning_tokens",
)


def _field(obj: Any, name: str) -> int:
    value = obj.get(name, 0) if isinstance(obj, dict) else getattr(obj, name, 0)
    return int(value or 0)


#: Placeholder some gateway adapters put in a redacted thinking block when
#: the original reasoning was replaced by a summary.
_REDACTED_PLACEHOLDER = "skip/thought/signature/validator"


def _reasoning_block_text(item) -> str:
    """Return the readable text from one Inspect reasoning content block.

    The Anthropic-compatible gateway used during testing returns thoughts as
    redacted blocks whose readable text is in ``summary`` rather than
    ``reasoning``.  Older responses put it directly in ``reasoning``.
    """
    reasoning = str(getattr(item, "reasoning", "") or "").strip()
    summary = str(getattr(item, "summary", "") or "").strip()
    if getattr(item, "redacted", False) or reasoning == _REDACTED_PLACEHOLDER:
        return summary or "[redacted]"
    return reasoning or summary or "[redacted]"


def reasoning_text(sample) -> str:
    """Render every assistant reasoning block, keyed by message index."""
    parts: list[str] = []
    for index, message in enumerate(sample.messages or []):
        if getattr(message, "role", None) != "assistant":
            continue
        content = getattr(message, "content", None)
        if not isinstance(content, list):
            continue
        blocks: list[str] = []
        for item in content:
            if getattr(item, "type", None) != "reasoning":
                continue
            text = _reasoning_block_text(item)
            if text.strip():
                blocks.append(text.strip())
        if blocks:
            parts.append(f"[{index}] assistant\n" + "\n\n".join(blocks))
    return "\n\n".join(parts) + ("\n" if parts else "")


def _split(sample, log: EvalLog) -> str:
    metadata = sample.metadata or {}
    split = metadata.get("split")
    if split:
        return str(split)
    task = str(getattr(log.eval, "task", "") or "")
    if task.startswith("hqbd_"):
        return task[len("hqbd_") :]
    return "unknown"


def token_stats(sample, log: EvalLog) -> dict[str, Any]:
    by_model: dict[str, dict[str, int]] = {}
    for model, usage in (sample.model_usage or {}).items():
        by_model[str(model)] = {name: _field(usage, name) for name in TOKEN_FIELDS}
    totals = {
        name: sum(usage[name] for usage in by_model.values())
        for name in TOKEN_FIELDS
    }
    return {
        "sample_id": sample.id,
        "split": _split(sample, log),
        "task": getattr(log.eval, "task", None),
        "models": by_model,
        "totals": totals,
    }


def _write_sample(root: Path, log: EvalLog, sample) -> list[Path]:
    directory = root / _split(sample, log) / str(sample.id)
    directory.mkdir(parents=True, exist_ok=True)
    reasoning_path = directory / "reasoning.txt"
    reasoning_path.write_text(reasoning_text(sample), encoding="utf-8")
    stats_path = directory / "token_stats.json"
    stats_path.write_text(
        json.dumps(token_stats(sample, log), ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    return [reasoning_path, stats_path]


def export_log(log: EvalLog, runs_root: Path | None = None) -> list[Path]:
    """Write ``reasoning.txt`` and ``token_stats.json`` for every sample."""
    root = Path(runs_root) if runs_root is not None else paths.RUNS
    samples = log.samples
    if not samples and log.location:
        samples = read_eval_log(str(log.location)).samples
    written: list[Path] = []
    for sample in samples or []:
        written.extend(_write_sample(root, log, sample))
    return written


def export_logs(logs: list[EvalLog], runs_root: Path | None = None) -> list[Path]:
    written: list[Path] = []
    for log in logs:
        written.extend(export_log(log, runs_root=runs_root))
    return written


def export_files(files: list[Path], runs_root: Path | None = None) -> list[Path]:
    """Export the newest log per sample (by eval creation time)."""
    loaded = [(path, read_eval_log(str(path))) for path in files]
    loaded.sort(
        key=lambda item: (
            str(getattr(item[1].eval, "created", "") or ""),
            item[0].stat().st_mtime_ns,
        )
    )
    chosen: dict[tuple[str, str], tuple[EvalLog, object]] = {}
    for path, log in loaded:
        samples = log.samples
        if not samples and log.location:
            samples = read_eval_log(str(log.location)).samples
        for sample in samples or []:
            chosen[(_split(sample, log), str(sample.id))] = (log, sample)
    root = Path(runs_root) if runs_root is not None else paths.RUNS
    written: list[Path] = []
    for log, sample in chosen.values():
        written.extend(_write_sample(root, log, sample))
    return written
