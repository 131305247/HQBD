#!/usr/bin/env python
"""Launch the official ``inspect`` CLI with HQBD gateway credentials.

Credentials are loaded from ``config/hqbd.local.yaml`` (or the parent
checkout fallback) and exported to the child process without printing them.
All arguments after the launcher options are passed verbatim to ``inspect``:

    sg docker -c '.venv/bin/python run_inspect.py eval \\
        hqbd_inspect/official.py@agent_nocommercial -T agent=hqbd \\
        --limit 1 --max-tokens 64000 --display plain'

Launcher options (must precede the inspect command):
    --config PATH    gateway/local credential YAML
    --profile NAME   named model/API profile (default: first)
"""

from __future__ import annotations

import argparse
import os
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from hqbd_inspect.runner import export_environment, load_gateway


def _usage() -> str:
    return (
        "usage: run_inspect.py [--config PATH] [--profile NAME] <inspect args...>\n"
        "  e.g. run_inspect.py eval hqbd_inspect/official.py@agent_nocommercial "
        "-T agent=claude-code --model anthropic/<model>"
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(add_help=False)
    parser.add_argument("--config", type=Path, default=None)
    parser.add_argument("--profile", default=None)
    parser.add_argument("-h", "--help", action="store_true")
    parser.add_argument("inspect_args", nargs=argparse.REMAINDER)
    args = parser.parse_args(argv)

    if args.help or not args.inspect_args:
        print(_usage())
        return 0 if args.help else 2

    gateway = load_gateway(args.config, profile=args.profile)
    export_environment(gateway)

    # Default task model from the selected profile; an explicit --model flag
    # on the inspect command line still takes precedence.
    if not os.environ.get("INSPECT_EVAL_MODEL"):
        model = str(gateway["model"])
        os.environ["INSPECT_EVAL_MODEL"] = (
            model if "/" in model else f"anthropic/{model}"
        )

    # Match run_eval.py's 64K single-call output cap unless the caller chose
    # their own max-tokens/generate-config.
    inspect_args = list(args.inspect_args)
    explicit_gen = any(
        arg == "--generate-config"
        or arg.startswith("--generate-config=")
        or arg == "--max-tokens"
        or arg.startswith("--max-tokens=")
        for arg in inspect_args
    )
    if not explicit_gen and not os.environ.get("INSPECT_EVAL_MAX_TOKENS"):
        os.environ["INSPECT_EVAL_MAX_TOKENS"] = "64000"

    # Make the package importable by the official CLI (and custom solvers).
    old_path = os.environ.get("PYTHONPATH", "")
    os.environ["PYTHONPATH"] = (
        f"{ROOT}{os.pathsep}{old_path}" if old_path else str(ROOT)
    )

    executable = Path(sys.executable).parent / "inspect"
    if not executable.is_file():
        found = shutil.which("inspect")
        if not found:
            print("error: inspect CLI not found in this environment", file=sys.stderr)
            return 1
        executable = Path(found)

    os.execv(str(executable), [str(executable), *inspect_args])
    return 1  # unreachable


if __name__ == "__main__":
    raise SystemExit(main())
