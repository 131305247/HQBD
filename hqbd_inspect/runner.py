"""Run Inspect evaluations against the v0.2.3 splits.

The gateway credentials live in ``config/hqbd.local.yaml`` inside this
package (the only file allowed to hold the token).  The non-secret runtime
configuration and default agent/API profile live in ``config/hqbd.yaml``.
Credentials are loaded here and exported as ``ANTHROPIC_BASE_URL`` /
``ANTHROPIC_API_KEY`` for Inspect's Anthropic provider.  Nothing is printed or
logged.

No evaluation budgets are passed: ``message_limit``, ``token_limit``,
``time_limit`` and ``working_limit`` are all left at Inspect's defaults.
"""

from __future__ import annotations

import argparse
import os
from pathlib import Path
from typing import Any

import yaml
from inspect_ai import eval
from inspect_ai.model import GenerateConfig, Model, get_model

from . import paths
from .agents import list_agents, parse_agent_args
from .compat import install_anthropic_thinking_compat
from .dataset import load_app_config, load_split_rows
from .export import export_logs
from .tasks import SPLIT_DESCRIPTIONS, build_tasks

# Some Anthropic-compatible gateways stream thinking blocks without a signature.
install_anthropic_thinking_compat()

# Prefer a config inside this package so a published copy is self-contained;
# fall back to the v0.2.0 checkout used during development.
LOCAL_CONFIG = paths.CONFIG / "hqbd.local.yaml"
_DEV_FALLBACKS = (
    paths.HQBD_ROOT / "config" / "hqbd.local.yaml",
    paths.HQBD_ROOT / "configs" / "hqbd.local.yaml",
)
DEFAULT_CONFIG = (
    LOCAL_CONFIG
    if LOCAL_CONFIG.is_file()
    else next((path for path in _DEV_FALLBACKS if path.is_file()), LOCAL_CONFIG)
)
MAX_OUTPUT_TOKENS = paths.MAX_OUTPUT_TOKENS


def _app_defaults() -> dict[str, Any]:
    try:
        return load_app_config()
    except Exception:
        return {"agent": "hqbd", "api_profile": None}


def _config_path(config: Path | None = None) -> Path:
    path = Path(config) if config else DEFAULT_CONFIG
    if not path.is_file():
        raise FileNotFoundError(f"gateway config not found: {path}")
    return path


def _config_entries(config: Path | None = None) -> list[dict]:
    """Return named model/API profiles from a gateway YAML.

    Both ``models:`` (mapping name -> settings) and the legacy ``agents:``
    (list of entries with ``name``) are accepted.  No credential is returned
    by the listing helper below.
    """
    path = _config_path(config)
    with path.open(encoding="utf-8") as handle:
        data = yaml.safe_load(handle) or {}

    entries: list[dict] = []
    models = data.get("models")
    if isinstance(models, dict) and models:
        for name, entry in models.items():
            if not isinstance(entry, dict):
                raise ValueError(f"{path}: model profile {name!r} must be a mapping")
            entries.append({"name": str(name), **entry})
    else:
        agents = data.get("agents") or []
        if not isinstance(agents, list):
            raise ValueError(f"{path}: agents must be a list")
        for index, entry in enumerate(agents):
            if isinstance(entry, dict):
                name = str(entry.get("name") or f"agent{index}")
                entries.append({"name": name, **entry})
    if not entries:
        raise ValueError(f"{path}: no model profiles configured")
    return entries


def config_profiles(config: Path | None = None) -> list[dict[str, str]]:
    """List configured profile names and model names (never credentials)."""
    profiles = []
    for entry in _config_entries(config):
        profiles.append(
            {
                "name": str(entry.get("name") or ""),
                "model": str(entry.get("model_name") or entry.get("model") or ""),
            }
        )
    return profiles


def load_gateway(
    config: Path | None = None,
    *,
    profile: str | None = None,
    model_override: str | None = None,
) -> dict[str, str | dict[str, str]]:
    path = _config_path(config)
    entries = _config_entries(config)
    if profile is None:
        configured = _app_defaults().get("api_profile")
        profile = str(configured) if configured else None
    if profile:
        matched = [entry for entry in entries if entry.get("name") == profile]
        if not matched:
            names = ", ".join(str(entry["name"]) for entry in entries)
            raise ValueError(f"{path}: profile {profile!r} not found (have: {names})")
        agent = matched[0]
    else:
        agent = entries[0]
    model = str(
        model_override or agent.get("model_name") or agent.get("model") or ""
    ).strip()
    raw_env = agent.get("env") or {}
    if not isinstance(raw_env, dict):
        raise ValueError(f"{path}: env for profile {agent.get('name')!r} must be a mapping")
    env = {
        str(key): str(value)
        for key, value in raw_env.items()
        if value is not None
    }
    base_url = str(
        env.get("ANTHROPIC_BASE_URL") or agent.get("base_url") or ""
    ).strip()
    token = str(
        env.get("ANTHROPIC_AUTH_TOKEN")
        or env.get("ANTHROPIC_API_KEY")
        or agent.get("token")
        or ""
    ).strip()
    if not model:
        raise ValueError(f"{path}: model_name is required for profile {agent.get('name')!r}")
    if not env and not token:
        raise ValueError(f"{path}: env/credentials are required for profile {agent.get('name')!r}")
    return {
        "model": model,
        "base_url": base_url,
        "token": token,
        "env": env,
        "profile": str(agent.get("name") or ""),
    }


def export_environment(gateway: dict) -> None:
    # Export all configured provider variables (e.g. OPENAI_API_KEY as well as
    # the Anthropic gateway settings).  Values are never printed or logged.
    for key, value in (gateway.get("env") or {}).items():
        if value:
            os.environ[str(key)] = str(value)
    if gateway.get("base_url"):
        os.environ["ANTHROPIC_BASE_URL"] = str(gateway["base_url"])
    if gateway.get("token"):
        # Inspect reads ANTHROPIC_API_KEY; the gateway also accepts the bearer form.
        os.environ["ANTHROPIC_API_KEY"] = str(gateway["token"])
        os.environ["ANTHROPIC_AUTH_TOKEN"] = str(gateway["token"])


def _model(spec: str) -> Model:
    return get_model(
        spec if "/" in spec else f"anthropic/{spec}",
        config=GenerateConfig(max_tokens=MAX_OUTPUT_TOKENS),
    )


def _split_counts(split: str) -> tuple[int, int]:
    """Return ``(registered, runnable)`` for one split."""
    if not paths.split_dir(split).is_dir():
        return 0, 0
    rows = load_split_rows(split)
    return len(rows), sum(1 for row in rows if row.get("runnable"))


def resolve_splits(splits: list[str]) -> tuple[list[str], list[str]]:
    """Split a request into splits with runnable samples and skipped splits.

    ``all`` expands to every registered class.  Splits whose records all need
    a licensed/commercial toolchain are reported once and never passed to
    Inspect; silently dropping them would make ``--splits all`` look like a
    complete 1289-task run.
    """
    requested: list[str] = []
    for split in splits:
        if split == "all":
            requested.extend(paths.ALL_SPLITS)
        elif split in paths.ALL_SPLITS:
            requested.append(split)
        else:
            raise ValueError(f"unknown split {split!r}")
    requested = list(dict.fromkeys(requested))
    runnable: list[str] = []
    skipped: list[str] = []
    for split in requested:
        _, n_runnable = _split_counts(split)
        if n_runnable:
            runnable.append(split)
        else:
            skipped.append(split)
    if skipped:
        print(
            "registered but no runnable samples here (commercial/licensed "
            "toolchain): " + ", ".join(skipped)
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
    agent: str | None = None,
    agent_args: dict | None = None,
    model: str | None = None,
    judge_model: str | None = None,
    profile: str | None = None,
    max_sandboxes: int = 8,
    max_connections: int = 8,
    retry_on_error: int = 2,
    display: str = "plain",
):
    gateway = load_gateway(
        config, profile=profile, model_override=model
    )
    export_environment(gateway)
    if not agent:
        agent = str(_app_defaults().get("agent") or "hqbd")
    model_spec = str(gateway["model"])
    judge_spec = judge_model or model_spec
    task_model = _model(model_spec)
    judge = _model(judge_spec)

    runnable, _ = resolve_splits(splits)
    tasks = build_tasks(
        runnable,
        limit=limit,
        ids=ids,
        agent=agent,
        agent_args=agent_args,
    )
    print(
        f"agent={agent} model={model_spec} judge={judge_spec} "
        f"profile={gateway.get('profile') or '-'}"
    )
    for task in tasks:
        print(
            f"{task.name}: {len(task.dataset)} samples "
            f"({task.metadata['description']})"
        )

    target_dir = Path(log_dir) if log_dir else paths.LOGS
    target_dir.mkdir(parents=True, exist_ok=True)
    logs = eval(
        tasks,
        model=task_model,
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
        prog="qbd run",
        description="Run HQBD v0.2.3 as Inspect tasks",
    )
    parser.add_argument(
        "--splits",
        nargs="+",
        default=["all"],
        choices=[*paths.ALL_SPLITS, "all"],
        help=(
            "classes to run (default: all; commercial classes are registered "
            "but skipped when they have no runnable samples)"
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
    parser.add_argument(
        "--profile",
        default=None,
        help=(
            "named model/API profile from config/hqbd.local.yaml "
            "(default: config/hqbd.yaml api_profile, else first)"
        ),
    )
    parser.add_argument(
        "--model",
        default=None,
        help=(
            "override model name for task and judge (provider prefix optional; "
            "use e.g. openai/gpt-5 for non-Anthropic providers)"
        ),
    )
    parser.add_argument(
        "--judge-model",
        default=None,
        help="override model used for the comprehension LLM judge",
    )
    parser.add_argument(
        "--agent",
        default=None,
        help=(
            "agent for agentic splits: hqbd, claude-code, codex, ... or a custom "
            "module.path:factory / file.py@factory (default: config/hqbd.yaml agent)"
        ),
    )
    parser.add_argument(
        "--agent-arg",
        action="append",
        default=None,
        metavar="KEY=VALUE",
        help="extra keyword argument passed to the selected agent factory",
    )
    parser.add_argument(
        "--list-agents",
        action="store_true",
        help="print built-in agents and exit",
    )
    parser.add_argument(
        "--list-profiles",
        action="store_true",
        help="print configured model/API profiles (without credentials) and exit",
    )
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

    if args.list_agents:
        for name, description in list_agents():
            print(f"{name:14} {description}")
        print(
            "custom         module.path:factory or path/to/agent.py@factory "
            "(use --agent-arg KEY=VALUE)"
        )
        return 0

    if args.list_profiles:
        for profile in config_profiles(args.config):
            print(f"{profile['name']:14} model={profile['model']}")
        return 0

    if args.list_splits:
        for split in paths.ALL_SPLITS:
            total, n_runnable = _split_counts(split)
            print(
                f"{split:22} total={total:4} runnable={n_runnable:4} "
                f"non_runnable={total - n_runnable:4} "
                f"{SPLIT_DESCRIPTIONS[split]}"
            )
        return 0

    logs = run(
        args.splits,
        limit=args.limit,
        ids=args.ids,
        config=args.config,
        log_dir=args.log_dir,
        agent=args.agent,
        agent_args=parse_agent_args(args.agent_arg),
        model=args.model,
        judge_model=args.judge_model,
        profile=args.profile,
        max_sandboxes=args.max_sandboxes,
        max_connections=args.max_connections,
        retry_on_error=args.retry_on_error,
        display=args.display,
    )
    for log in logs:
        print(f"{log.eval.task}: status={log.status} log={log.location}")
    return 0 if all(log.status == "success" for log in logs) else 1
