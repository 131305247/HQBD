"""Run Inspect evaluations against the v0.2.2 splits.

The gateway credentials live in ``configs/hqbd.local.yaml`` inside this
package, or in ``HQBD_ROOT/configs/hqbd.local.yaml`` when running from the
development checkout (the only file allowed to hold the token).  They are
loaded here and exported as
``ANTHROPIC_BASE_URL`` / ``ANTHROPIC_API_KEY`` for Inspect's Anthropic
provider.  Nothing is printed or logged.

No evaluation budgets are passed: ``message_limit``, ``token_limit``,
``time_limit`` and ``working_limit`` are all left at Inspect's defaults.
"""

from __future__ import annotations

import argparse
import os
from pathlib import Path

import yaml
from inspect_ai import eval
from inspect_ai.model import GenerateConfig, Model, get_model

from . import paths
from .build import TOOLCHAINS
from .export import export_logs
from .tasks import SPLIT_DESCRIPTIONS, build_tasks
from .util import read_jsonl

# Prefer a config inside this package so a published copy is self-contained;
# fall back to the v0.2.0 checkout used during development.
LOCAL_CONFIG = paths.ROOT / "configs" / "hqbd.local.yaml"
DEFAULT_CONFIG = (
    LOCAL_CONFIG
    if LOCAL_CONFIG.is_file()
    else paths.HQBD_ROOT / "configs" / "hqbd.local.yaml"
)
MAX_OUTPUT_TOKENS = paths.MAX_OUTPUT_TOKENS


def load_gateway(config: Path | None = None) -> dict[str, str]:
    path = Path(config) if config else DEFAULT_CONFIG
    if not path.is_file():
        raise FileNotFoundError(f"gateway config not found: {path}")
    with path.open(encoding="utf-8") as handle:
        data = yaml.safe_load(handle) or {}
    agents = data.get("agents") or []
    if not agents:
        raise ValueError(f"{path}: no agents configured")
    agent = agents[0]
    model = str(agent.get("model_name") or "").strip()
    env = agent.get("env") or {}
    base_url = str(env.get("ANTHROPIC_BASE_URL") or "").strip()
    token = str(
        env.get("ANTHROPIC_AUTH_TOKEN") or env.get("ANTHROPIC_API_KEY") or ""
    ).strip()
    if not model or not token:
        raise ValueError(f"{path}: model_name and auth token are required")
    return {"model": model, "base_url": base_url, "token": token}


def export_environment(gateway: dict[str, str]) -> None:
    if gateway["base_url"]:
        os.environ["ANTHROPIC_BASE_URL"] = gateway["base_url"]
    # Inspect reads ANTHROPIC_API_KEY; the gateway also accepts the bearer form.
    os.environ["ANTHROPIC_API_KEY"] = gateway["token"]
    os.environ["ANTHROPIC_AUTH_TOKEN"] = gateway["token"]


def _model(spec: str) -> Model:
    return get_model(
        spec if "/" in spec else f"anthropic/{spec}",
        config=GenerateConfig(max_tokens=MAX_OUTPUT_TOKENS),
    )


def resolve_splits(splits: list[str]) -> tuple[list[str], list[str]]:
    """Split a request into runnable and registered-but-non-runnable splits.

    ``all`` expands to every registered split.  Non-runnable splits are
    reported once and never passed to Inspect; silently dropping them would
    make ``--splits all`` look like a complete 1289-task run.
    """
    requested: list[str] = []
    for split in splits:
        if split == "all":
            requested.extend(paths.ALL_SPLITS)
        elif split in paths.ALL_SPLITS:
            requested.append(split)
        else:
            raise ValueError(f"unknown split {split!r}")
    # Preserve order, drop duplicates.
    requested = list(dict.fromkeys(requested))
    runnable = [s for s in requested if s in paths.RUNNABLE_SPLITS]
    skipped = [s for s in requested if s in paths.NONRUNNABLE_SPLITS]
    if skipped:
        print(
            "registered but not runnable here (licensed EDA/VCS): "
            + ", ".join(skipped)
        )
    if not runnable:
        raise ValueError("no runnable split selected")
    return runnable, skipped


def run(
    splits: list[str],
    *,
    limit: int | None = None,
    ids: list[str] | None = None,
    config: Path | None = None,
    log_dir: Path | None = None,
    max_sandboxes: int = 8,
    max_connections: int = 8,
    retry_on_error: int = 2,
    display: str = "plain",
):
    gateway = load_gateway(config)
    export_environment(gateway)
    model = _model(gateway["model"])
    judge = _model(gateway["model"])

    runnable, _ = resolve_splits(splits)
    tasks = build_tasks(runnable, limit=limit, ids=ids)
    for task in tasks:
        print(
            f"{task.name}: {len(task.dataset)} samples "
            f"({task.metadata['description']})"
        )

    target_dir = Path(log_dir) if log_dir else paths.LOGS
    target_dir.mkdir(parents=True, exist_ok=True)
    logs = eval(
        tasks,
        model=model,
        model_roles={"judge": judge},
        log_dir=str(target_dir),
        max_sandboxes=max_sandboxes,
        max_connections=max_connections,
        fail_on_error=False,
        continue_on_fail=True,
        retry_on_error=retry_on_error,
        sandbox_cleanup=True,
        display=display,
    )
    try:
        export_logs(logs)
    except Exception as exc:  # export must not hide a completed evaluation
        print(f"warning: failed to export reasoning/token stats: {exc}")
    return logs


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Run HQBD v0.2.2 (CVDP + HWE) as Inspect tasks"
    )
    parser.add_argument(
        "--splits",
        nargs="+",
        default=list(paths.RUNNABLE_SPLITS),
        choices=[*paths.ALL_SPLITS, "all"],
        help=(
            "splits to run (default: the five runnable splits; 'all' expands "
            "to every registered split and skips the non-runnable ones)"
        ),
    )
    parser.add_argument(
        "--list-splits",
        action="store_true",
        help="print every registered split with count/type/runnable flag and exit",
    )
    parser.add_argument("--limit", type=int, default=None, help="first N samples per split")
    parser.add_argument("--ids", nargs="+", default=None, help="explicit sample ids")
    parser.add_argument("--config", type=Path, default=None, help="gateway YAML")
    parser.add_argument("--log-dir", type=Path, default=None)
    parser.add_argument("--max-sandboxes", type=int, default=8)
    parser.add_argument("--max-connections", type=int, default=8)
    parser.add_argument(
        "--retry-on-error",
        type=int,
        default=2,
        help="retries for transient model/gateway errors (default: 2)",
    )
    parser.add_argument("--display", default="plain", choices=["plain", "full", "log", "none"])
    args = parser.parse_args(argv)

    if args.list_splits:
        for split in paths.ALL_SPLITS:
            path = paths.split_path(split)
            count = len(read_jsonl(path)) if path.is_file() else 0
            runnable = split in paths.RUNNABLE_SPLITS
            print(
                f"{split:22} {count:4}  runnable={str(runnable):5} "
                f"toolchain={TOOLCHAINS[split]:12} {SPLIT_DESCRIPTIONS[split]}"
            )
        return 0

    logs = run(
        args.splits,
        limit=args.limit,
        ids=args.ids,
        config=args.config,
        log_dir=args.log_dir,
        max_sandboxes=args.max_sandboxes,
        max_connections=args.max_connections,
        retry_on_error=args.retry_on_error,
        display=args.display,
    )
    for log in logs:
        print(f"{log.eval.task}: status={log.status} log={log.location}")
    return 0 if all(log.status == "success" for log in logs) else 1
