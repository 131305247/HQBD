"""Unified ``qbd`` command-line interface for HQBD v0.2.3.

Examples::

    qbd list
    qbd list --split agent_nocommercial
    qbd show hqbd__agentic_64b66b_codec_0001
    qbd run --split agent_nocommercial --task hqbd__agentic_64b66b_codec_0001 --agent hqbd
    qbd add ./my-task-bundle --split agent_nocommercial
    qbd remove hqbd__agentic_64b66b_codec_0001 --yes
    qbd check
    qbd manifest --write
    qbd config set-agent claude-code
    qbd config set-profile default
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import sys
import tempfile
from pathlib import Path
from typing import Any

from . import dataset, manifest, paths


def _ensure_root_on_path() -> None:
    root = str(paths.ROOT)
    if root not in sys.path:
        sys.path.insert(0, root)


def _load_config() -> dict[str, Any]:
    return dataset.load_dataset_config()


def _print_error(message: str) -> int:
    print(f"error: {message}", file=sys.stderr)
    return 1


def _find_task_dirs(task_id: str, split: str | None = None) -> list[tuple[str, Path]]:
    splits = [split] if split else list(paths.SPLITS)
    unknown = set(splits) - set(paths.SPLITS)
    if unknown:
        raise ValueError(f"unknown split(s): {sorted(unknown)}")
    found: list[tuple[str, Path]] = []
    for name in splits:
        directory = paths.task_dir(name, task_id)
        if directory.is_dir():
            found.append((name, directory))
    return found


def _single_task(task_id: str, split: str | None = None) -> tuple[str, Path]:
    found = _find_task_dirs(task_id, split)
    if not found:
        raise ValueError(
            f"task {task_id!r} not found"
            + (f" in split {split!r}" if split else "")
        )
    if len(found) > 1:
        names = ", ".join(name for name, _ in found)
        raise ValueError(
            f"task {task_id!r} exists in multiple splits ({names}); pass --split"
        )
    return found[0]


def _manifest_summary(info: dict[str, Any]) -> str:
    return (
        f"{info.get('total', 0)} tasks: "
        f"{info.get('runnable_total', 0)} runnable, "
        f"{info.get('non_runnable_total', 0)} non-runnable"
    )


def _write_manifest_quiet() -> dict[str, Any]:
    return manifest.write_manifest()


def cmd_list(args: argparse.Namespace) -> int:
    cfg = _load_config()
    if not args.split and not args.ids:
        for split in paths.SPLITS:
            rows = dataset.load_split_rows(split, config=cfg)
            runnable = sum(1 for row in rows if row.get("runnable"))
            print(
                f"{split:22} total={len(rows):4} runnable={runnable:4} "
                f"non_runnable={len(rows) - runnable:4}"
            )
        return 0

    splits = [args.split] if args.split else list(paths.SPLITS)
    if any(split not in paths.SPLITS for split in splits):
        return _print_error(f"unknown split(s): {sorted(set(splits) - set(paths.SPLITS))}")
    wanted = set(args.ids) if args.ids else None
    count = 0
    for split in splits:
        rows = dataset.load_split_rows(split, config=cfg)
        if wanted is not None:
            rows = [row for row in rows if row["id"] in wanted]
        if args.runnable_only:
            rows = [row for row in rows if row.get("runnable")]
        if args.limit is not None:
            rows = rows[: args.limit]
        for row in rows:
            print(
                f"{row['id']}\t{row['split']}\t{row['mode']}\t"
                f"runnable={str(bool(row.get('runnable'))).lower()}\t"
                f"workdir={row.get('workdir') or '-'}"
            )
            count += 1
    if count == 0:
        print("no matching tasks")
    return 0


def cmd_show(args: argparse.Namespace) -> int:
    cfg = _load_config()
    try:
        split, directory = _single_task(args.id, args.split)
    except ValueError as exc:
        return _print_error(str(exc))
    try:
        document = dataset.read_task_document(directory)
        record = dataset.resolve_record(
            document, split, cfg, where=f"tasks/{split}/{args.id}/task.json"
        )
    except Exception as exc:  # noqa: BLE001
        return _print_error(str(exc))
    if args.json:
        print(json.dumps(record, ensure_ascii=False, indent=2, sort_keys=True))
        return 0
    print(f"id: {record['id']}")
    print(f"split: {record['split']}")
    print(f"category: {record['category']}")
    print(f"license: {record['license']}")
    print(f"mode: {record['mode']}")
    print(f"runnable: {str(bool(record['runnable'])).lower()}")
    print(f"compose: {record.get('compose') or '-'}")
    print(f"image: {record.get('image') or '-'}")
    print(f"workdir: {record.get('workdir') or '-'}")
    print(f"workspace: {record.get('workspace') or '-'}")
    print(f"initial_workspace: {record.get('initial_workspace') or '-'}")
    print(f"requirements: {record.get('requirements') or '-'}")
    if record.get("verifier"):
        print(f"verifier: {json.dumps(record['verifier'], ensure_ascii=False)}")
    print(f"bundle: {directory.relative_to(paths.ROOT).as_posix()}")
    files = sorted(
        entry.name for entry in directory.iterdir() if not entry.name.startswith(".")
    )
    print(f"files: {', '.join(files)}")
    return 0


def _check_bundle_row(row: dict[str, Any], target: Path) -> list[str]:
    """Check a newly added bundle against its resolved runtime paths."""
    errors: list[str] = []
    if row.get("runnable"):
        compose = row.get("compose") or ""
        if compose:
            if not (paths.ROOT / compose).is_file():
                errors.append(f"missing compose file: {compose}")
        elif row.get("mode") != "comprehension":
            errors.append("runnable task has no compose file")
        for key in ("workspace", "initial_workspace"):
            value = row.get(key)
            if value and not (paths.ROOT / value).is_dir():
                errors.append(f"missing {key}: {value}")
    verifier = row.get("verifier") or {}
    task_dir_meta = verifier.get("task_dir")
    task_dir = paths.ROOT / task_dir_meta if task_dir_meta else target
    if not task_dir.is_dir():
        errors.append(f"missing task directory: {task_dir}")
    script = verifier.get("script")
    if script:
        tests_dir = verifier.get("tests")
        base = task_dir / tests_dir if tests_dir else task_dir
        if not (base / script).is_file():
            errors.append(f"missing verifier script: {(base / script)}")
    if row.get("mode") == "comprehension" and row.get("reference") is None:
        errors.append("comprehension task has no reference")
    return errors


def cmd_add(args: argparse.Namespace) -> int:
    source = Path(args.source).expanduser().resolve()
    if not source.is_dir():
        return _print_error(f"bundle source is not a directory: {source}")
    source_json = source / "task.json"
    if not source_json.is_file():
        return _print_error(
            f"{source}: task.json not found (a bundle needs task.json and "
            "whatever tests/environment files it uses)"
        )
    if args.split not in paths.SPLITS:
        return _print_error(f"unknown split {args.split!r}")
    try:
        document = json.loads(source_json.read_text(encoding="utf-8"))
        if not isinstance(document, dict):
            raise ValueError("task.json must contain a JSON object")
    except Exception as exc:  # noqa: BLE001
        return _print_error(f"{source_json}: {exc}")

    task_id = args.id or document.get("id")
    if not isinstance(task_id, str) or not task_id:
        return _print_error("task id is required (set in task.json or pass --id)")
    if "/" in task_id or "\\" in task_id or task_id in (".", ".."):
        return _print_error(f"invalid task id: {task_id!r}")
    if args.id:
        document = dict(document)
        document["id"] = task_id

    cfg = _load_config()
    try:
        preview = dataset.resolve_record(
            document, args.split, cfg, where=f"{source}/task.json"
        )
    except Exception as exc:  # noqa: BLE001
        return _print_error(str(exc))

    target = paths.task_dir(args.split, task_id)
    if target.exists() and not args.force:
        return _print_error(
            f"task already exists: {target} (pass --force to replace it)"
        )

    backup: Path | None = None
    backup_parent: Path | None = None
    try:
        if target.exists():
            backup_parent = Path(
                tempfile.mkdtemp(prefix=f".{task_id}.backup.", dir=str(target.parent))
            )
            backup = backup_parent / "old"
            shutil.move(str(target), str(backup))
        target.parent.mkdir(parents=True, exist_ok=True)
        shutil.copytree(source, target, symlinks=True)
        if args.id:
            target_json = target / "task.json"
            target_json.write_text(
                json.dumps(
                    document,
                    ensure_ascii=False,
                    sort_keys=True,
                    separators=(",", ":"),
                ),
                encoding="utf-8",
            )
        document_after = dataset.read_task_document(target)
        record = dataset.resolve_record(
            document_after,
            args.split,
            cfg,
            where=f"tasks/{args.split}/{task_id}/task.json",
        )
        bundle_errors = _check_bundle_row(record, target)
        if bundle_errors:
            raise ValueError("; ".join(bundle_errors))
        manifest.write_manifest()
        # Verify the whole dataset structure without the slow trace scan.
        _ensure_root_on_path()
        from validate_dataset import validate as validate_dataset

        errors = validate_dataset(scan_traces=False)
        if errors:
            raise ValueError("dataset validation failed: " + "; ".join(errors[:5]))
    except Exception as exc:  # noqa: BLE001
        if target.exists():
            shutil.rmtree(target)
        if backup is not None and backup.exists():
            shutil.move(str(backup), str(target))
        if backup_parent is not None and backup_parent.exists():
            shutil.rmtree(backup_parent)
        try:
            manifest.write_manifest()
        except Exception:
            pass
        return _print_error(f"add failed: {exc}")

    if backup_parent is not None and backup_parent.exists():
        shutil.rmtree(backup_parent)
    info = manifest.read_manifest()
    print(
        f"added {task_id} to {args.split} ({target.relative_to(paths.ROOT).as_posix()}); "
        f"{_manifest_summary(info)}"
    )
    return 0


def cmd_remove(args: argparse.Namespace) -> int:
    try:
        split, directory = _single_task(args.id, args.split)
    except ValueError as exc:
        return _print_error(str(exc))
    if not args.yes:
        if not sys.stdin.isatty():
            return _print_error("refusing to remove without --yes in non-interactive mode")
        answer = input(f"Remove task {args.id} from {split} ({directory})? [y/N] ")
        if answer.strip().lower() not in ("y", "yes"):
            print("cancelled")
            return 0
    shutil.rmtree(directory)
    manifest.write_manifest()
    info = manifest.read_manifest()
    print(
        f"removed {args.id} from {split}; {_manifest_summary(info)}"
    )
    return 0


def cmd_manifest(args: argparse.Namespace) -> int:
    info = manifest.build_manifest()
    if args.write:
        manifest.write_manifest(info)
        print(
            f"wrote {paths.MANIFEST.relative_to(paths.ROOT).as_posix()}: "
            f"{_manifest_summary(info)}"
        )
    else:
        print(manifest.render_manifest(info), end="")
    return 0


def _print_validation_errors(errors: list[str]) -> int:
    for error in errors[:100]:
        print(f"ERROR: {error}")
    if len(errors) > 100:
        print(f"... and {len(errors) - 100} more")
    return 1


def cmd_check(args: argparse.Namespace) -> int:
    _ensure_root_on_path()
    from validate_dataset import validate as validate_dataset

    errors = validate_dataset(
        scan_traces=not args.skip_trace_scan,
        allow_missing_heavy=args.allow_missing_heavy,
    )
    if errors:
        return _print_validation_errors(errors)
    info = manifest.read_manifest()
    print(
        f"ok: {info['total']} tasks across {len(paths.SPLITS)} classes "
        f"({info['runnable_total']} runnable, "
        f"{info['non_runnable_total']} non-runnable)"
    )
    return 0


def cmd_agents(_args: argparse.Namespace) -> int:
    from .agents import list_agents

    for name, description in list_agents():
        print(f"{name:14} {description}")
    print(
        "custom         module.path:factory or path/to/agent.py@factory "
        "(use --agent-arg KEY=VALUE)"
    )
    return 0


def cmd_profiles(args: argparse.Namespace) -> int:
    from .runner import config_profiles

    try:
        profiles = config_profiles(Path(args.config) if args.config else None)
    except Exception as exc:  # noqa: BLE001
        return _print_error(str(exc))
    for profile in profiles:
        print(f"{profile['name']:14} model={profile['model']}")
    return 0


def _update_yaml_scalar(
    path: Path, key: str, value: str | None, *, append: bool = False
) -> None:
    if value is not None:
        value = value.strip()
        if not value or any(ch in value for ch in "\r\n"):
            raise ValueError(f"invalid value for {key}")
    text = path.read_text(encoding="utf-8")
    pattern = re.compile(rf"(?m)^{re.escape(key)}:.*$")
    rendered = "null" if value is None else json.dumps(value, ensure_ascii=False)
    matches = pattern.findall(text)
    if len(matches) == 1:
        updated = pattern.sub(f"{key}: {rendered}", text, count=1)
    elif len(matches) == 0 and append:
        suffix = "" if text.endswith("\n") or not text else "\n"
        updated = f"{text}{suffix}{key}: {rendered}\n"
    else:
        raise ValueError(f"{path}: expected exactly one top-level `{key}` line")
    path.write_text(updated, encoding="utf-8")


def _update_config_scalar(key: str, value: str | None) -> None:
    _update_yaml_scalar(paths.CONFIG_FILE, key, value)
    manifest.write_manifest()


def cmd_config(args: argparse.Namespace) -> int:
    action = args.action or "show"
    if action == "show":
        app = dataset.load_app_config()
        print(f"config: {app['path']}")
        print(f"agent: {app.get('agent')}")
        print(f"api_profile: {app.get('api_profile')}")
        print(f"local_config: {paths.CONFIG / 'hqbd.local.yaml'}")
        return 0
    if action == "set-agent":
        if not args.value:
            return _print_error("config set-agent requires an agent name")
        try:
            _update_config_scalar("agent", args.value)
        except Exception as exc:  # noqa: BLE001
            return _print_error(str(exc))
        print(f"agent: {args.value}")
        return 0
    if action == "set-profile":
        if not args.value:
            return _print_error("config set-profile requires a profile name (or 'none')")
        value = None if args.value == "none" else args.value
        local_path = paths.CONFIG / "hqbd.local.yaml"
        if not local_path.is_file():
            return _print_error(
                f"missing {local_path}; copy config/hqbd.example.yaml there first"
            )
        if value is not None:
            from .runner import config_profiles

            try:
                names = {p["name"] for p in config_profiles()}
            except Exception as exc:  # noqa: BLE001
                return _print_error(str(exc))
            if value not in names:
                return _print_error(
                    f"unknown profile {value!r}; run `qbd profiles` to list profiles"
                )
        try:
            # Profile names are model/API metadata, so the selection lives in
            # the gitignored local config, never in tracked config/hqbd.yaml.
            _update_yaml_scalar(local_path, "api_profile", value, append=True)
        except Exception as exc:  # noqa: BLE001
            return _print_error(str(exc))
        print(f"api_profile: {value if value is not None else 'null (first)'}")
        return 0
    return _print_error(f"unknown config action: {action}")


def _normalize_run_args(argv: list[str]) -> list[str]:
    """Accept convenient singular aliases before delegating to runner.main."""
    result: list[str] = []
    tasks: list[str] = []
    index = 0
    while index < len(argv):
        arg = argv[index]
        if arg == "--task":
            if index + 1 >= len(argv):
                result.append(arg)
            else:
                tasks.append(argv[index + 1])
                index += 2
                continue
        elif arg.startswith("--task="):
            tasks.append(arg.split("=", 1)[1])
        elif arg == "--split":
            result.append("--splits")
        elif arg.startswith("--split="):
            result.append("--splits=" + arg.split("=", 1)[1])
        else:
            result.append(arg)
        index += 1
    if tasks:
        result.extend(["--ids", *tasks])
    return result


def cmd_run(argv: list[str]) -> int:
    from .runner import main as runner_main

    return runner_main(_normalize_run_args(argv))


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="qbd",
        description="HQBD unified CLI: tasks, config, checks, and evaluation",
    )
    sub = parser.add_subparsers(dest="command", required=True)

    p = sub.add_parser("list", aliases=["ls"], help="list splits or tasks")
    p.add_argument("--split", choices=paths.SPLITS, default=None)
    p.add_argument("--ids", nargs="+", default=None)
    p.add_argument("--runnable-only", action="store_true")
    p.add_argument("--limit", type=int, default=None)
    p.set_defaults(func=cmd_list)

    p = sub.add_parser("show", help="show one task bundle")
    p.add_argument("id")
    p.add_argument("--split", choices=paths.SPLITS, default=None)
    p.add_argument("--json", action="store_true")
    p.set_defaults(func=cmd_show)

    p = sub.add_parser("add", help="add a task bundle directory to a split")
    p.add_argument("source")
    p.add_argument("--split", required=True, choices=paths.SPLITS)
    p.add_argument("--id", default=None)
    p.add_argument("--force", action="store_true")
    p.set_defaults(func=cmd_add)

    p = sub.add_parser("remove", aliases=["rm"], help="remove a task bundle")
    p.add_argument("id")
    p.add_argument("--split", choices=paths.SPLITS, default=None)
    p.add_argument("--yes", "-y", action="store_true")
    p.set_defaults(func=cmd_remove)

    p = sub.add_parser("manifest", help="print or rebuild tasks/manifest.json")
    p.add_argument("--write", action="store_true")
    p.set_defaults(func=cmd_manifest)

    p = sub.add_parser("check", help="validate task bundles, config, and layout")
    p.add_argument("--skip-trace-scan", action="store_true")
    p.add_argument("--allow-missing-heavy", action="store_true")
    p.set_defaults(func=cmd_check)

    p = sub.add_parser("agents", help="list built-in agents")
    p.set_defaults(func=cmd_agents)

    p = sub.add_parser("profiles", help="list configured model/API profiles")
    p.add_argument("--config", default=None, help="gateway YAML override")
    p.set_defaults(func=cmd_profiles)

    p = sub.add_parser("config", help="show or change default agent/API profile")
    p.add_argument(
        "action",
        nargs="?",
        default="show",
        choices=["show", "set-agent", "set-profile"],
    )
    p.add_argument("value", nargs="?", default=None)
    p.set_defaults(func=cmd_config)

    p = sub.add_parser(
        "run",
        aliases=["eval"],
        add_help=False,
        help="run evaluation (same options as run_eval.py)",
    )
    p.set_defaults(func=None)
    return parser


def main(argv: list[str] | None = None) -> int:
    argv = list(sys.argv[1:] if argv is None else argv)
    if argv and argv[0] in ("run", "eval"):
        return cmd_run(argv[1:])
    parser = build_parser()
    args = parser.parse_args(argv)
    try:
        return int(args.func(args))
    except KeyboardInterrupt:
        return 130


if __name__ == "__main__":
    raise SystemExit(main())
