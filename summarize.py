#!/usr/bin/env python
"""Summarise Inspect ``.eval`` logs: scores, token usage and per-sample results."""

from __future__ import annotations

import argparse
from pathlib import Path

from inspect_ai.log import read_eval_log

from hqbd_inspect import paths


def _score_values(sample) -> str:
    if not sample.scores:
        return "n/a"
    parts = []
    for name, score in sample.scores.items():
        parts.append(f"{name}={score.value:g}")
    return " ".join(parts)


def summarize(path: Path) -> None:
    log = read_eval_log(str(path))
    print(f"\n== {path.name} ==")
    print(f"task={log.eval.task} status={log.status} model={log.eval.model}")
    if log.results and log.results.scores:
        for eval_score in log.results.scores:
            metrics = ", ".join(
                f"{name}={value.value:g}" for name, value in eval_score.metrics.items()
            )
            print(f"  {eval_score.name}: {metrics}")
    if log.stats and log.stats.model_usage:
        for model, usage in log.stats.model_usage.items():
            print(
                f"  tokens[{model}]: in={usage.input_tokens} out={usage.output_tokens} "
                f"total={usage.total_tokens} "
                f"cache_read={usage.input_tokens_cache_read} "
                f"cache_write={usage.input_tokens_cache_write}"
            )
    for sample in log.samples or []:
        tokens = sample.model_usage
        total = sum(u.total_tokens for u in tokens.values()) if tokens else 0
        error = f" error={sample.error.message[:80]}" if sample.error else ""
        print(
            f"  - {sample.id}: {_score_values(sample)} tokens={total}{error}"
        )


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("logs", nargs="*", type=Path, help=".eval files (default: logs/)")
    args = parser.parse_args()
    files = args.logs or sorted(paths.LOGS.rglob("*.eval"))
    if not files:
        print(f"no .eval logs in {paths.LOGS}")
        return 1
    for path in files:
        summarize(path)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
