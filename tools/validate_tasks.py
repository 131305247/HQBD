#!/usr/bin/env python
"""Static validation for generated Harbor tasks.

Checks the required task layout, reward plumbing, absence of commercial EDA
references, and leakage of evaluation material into agent-visible files.

Usage:
    python tools/validate_tasks.py
    python tools/validate_tasks.py --tasks tasks --expect-cvdp 98
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

FORBIDDEN_IN_VISIBLE = ("fix_patch", "tb_script", "test_patch", "problem_statement")
FORBIDDEN_IN_TESTS = ("__VERIF_EDA_IMAGE__", "licnetwork")


def repo_root() -> Path:
    return Path(__file__).resolve().parent.parent


def visible_texts(task: Path) -> list[Path]:
    paths = [task / "instruction.md"]
    env = task / "environment"
    if env.is_dir():
        paths.extend(path for path in env.rglob("*") if path.is_file())
    return [path for path in paths if path.is_file()]


def validate(tasks: Path, expect_cvdp: int, expect_hwe: int) -> list[str]:
    errors: list[str] = []
    dirs = sorted(path for path in tasks.iterdir() if path.is_dir())
    cvdp = [path for path in dirs if path.name.startswith("cvdp__")]
    hwe = [path for path in dirs if path.name.startswith("hwe__")]

    if expect_cvdp is not None and len(cvdp) != expect_cvdp:
        errors.append(f"CVDP task count {len(cvdp)} != {expect_cvdp}")
    if expect_hwe is not None and len(hwe) != expect_hwe:
        errors.append(f"HWE task count {len(hwe)} != {expect_hwe}")

    for task in dirs:
        name = task.name
        for required in ("task.toml", "instruction.md", "tests/test.sh"):
            if not (task / required).is_file():
                errors.append(f"{name}: missing {required}")
        env = task / "environment"
        if not env.is_dir() or not any(env.rglob("*")):
            errors.append(f"{name}: empty environment")
        tests = task / "tests"
        if not tests.is_dir() or not any(tests.rglob("*")):
            errors.append(f"{name}: empty tests")

        toml = (task / "task.toml").read_text(encoding="utf-8") if (task / "task.toml").is_file() else ""
        if 'docker_image = "' not in toml:
            errors.append(f"{name}: task.toml has no docker_image")
        if 'workdir = "' not in toml:
            errors.append(f"{name}: task.toml has no workdir")

        for path in visible_texts(task):
            text = path.read_text(encoding="utf-8", errors="replace")
            for token in FORBIDDEN_IN_VISIBLE:
                if token in text:
                    errors.append(f"{name}: {token!r} leaked into {path.relative_to(task)}")
            if "E:\\" in text or "C:\\" in text:
                errors.append(f"{name}: absolute path in {path.relative_to(task)}")

        test_sh = tests / "test.sh"
        if test_sh.is_file():
            text = test_sh.read_text(encoding="utf-8", errors="replace")
            if "reward.txt" not in text and "run_services.sh" not in text:
                errors.append(f"{name}: tests/test.sh does not write or delegate reward")
        for path in tests.rglob("*"):
            if not path.is_file():
                continue
            try:
                text = path.read_text(encoding="utf-8", errors="replace")
            except OSError:
                continue
            for token in FORBIDDEN_IN_TESTS:
                if token in text:
                    errors.append(f"{name}: {token} in tests/{path.relative_to(tests)}")

        if name.startswith("cvdp__"):
            run_services = tests / "run_services.sh"
            if not run_services.is_file():
                errors.append(f"{name}: missing tests/run_services.sh")
            else:
                text = run_services.read_text(encoding="utf-8", errors="replace")
                # CVDP .env files use `KEY = value`, which bash cannot source.
                if '. "$envfile"' in text:
                    errors.append(f"{name}: run_services.sh sources .env with bash")
                if "load_env()" not in text:
                    errors.append(f"{name}: run_services.sh has no .env parser")
                for command_file in re.findall(r'"(/tests/cmd_\d+\.sh)"', text):
                    if not (tests / Path(command_file).name).is_file():
                        errors.append(f"{name}: run_services.sh references missing {command_file}")
                for command_file in sorted(tests.glob("cmd_*.sh")):
                    if command_file.name not in text:
                        errors.append(f"{name}: {command_file.name} is never executed")
        if name.startswith("hwe__"):
            test_text = test_sh.read_text(encoding="utf-8", errors="replace")
            # prepare_script is baked into the image baseline; re-running it at
            # verification breaks finalized submodules.
            if "prepare_script.sh" in test_text:
                errors.append(f"{name}: test.sh re-runs prepare_script.sh")
            for required in ("tb_script.sh", "expected_tests.json", "check_reward.py"):
                if not (tests / required).is_file():
                    errors.append(f"{name}: missing tests/{required}")
            if not (task / "solution" / "solve.sh").is_file():
                errors.append(f"{name}: missing solution/solve.sh")

    return errors


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tasks", type=Path, default=repo_root() / "tasks")
    parser.add_argument("--expect-cvdp", type=int, default=98)
    parser.add_argument("--expect-hwe", type=int, default=172)
    args = parser.parse_args(argv)

    errors = validate(args.tasks, args.expect_cvdp, args.expect_hwe)
    if errors:
        print("FAIL")
        for error in errors:
            print(f"  - {error}")
        return 1
    print(
        f"OK: {args.expect_cvdp} CVDP + {args.expect_hwe} HWE task(s), "
        "layout and leakage checks passed"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
