#!/usr/bin/env python
"""Validate HQBD task bundles, runtime config, and release layout."""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from hqbd_inspect import agents, dataset, manifest, paths

LEGAL_FILE = re.compile(
    r"^(LICENSE|NOTICE|COPYING|PATENTS|COPYRIGHT|AUTHORS)([._-].*)?$",
    re.IGNORECASE,
)
BANNED = re.compile(r"cvdp|hwe", re.IGNORECASE)
LEGAL_DIRS = {Path("THIRD_PARTY_NOTICES")}


def _is_legal(relative: Path) -> bool:
    return bool(LEGAL_FILE.match(relative.name)) or relative.parts[:1] in {
        (d.name,) for d in LEGAL_DIRS
    }


def _scan_text(path: Path) -> bool:
    try:
        data = path.read_bytes()
    except OSError:
        return False
    if b"\0" in data[:8192]:
        return False
    try:
        text = data.decode("utf-8")
    except UnicodeDecodeError:
        return False
    return bool(BANNED.search(text))


def validate(
    *, scan_traces: bool = True, allow_missing_heavy: bool = False
) -> list[str]:
    errors: list[str] = []
    ids: set[str] = set()

    stored_manifest: dict | None = None
    if paths.MANIFEST.is_file():
        try:
            stored_manifest = manifest.read_manifest()
        except Exception as exc:  # noqa: BLE001 - collect validation errors
            errors.append(f"invalid manifest {paths.MANIFEST}: {exc}")
    else:
        errors.append(f"missing manifest: {paths.MANIFEST}")

    cfg: dict | None = None
    try:
        cfg = dataset.load_dataset_config()
    except Exception as exc:  # noqa: BLE001 - collect validation errors
        errors.append(str(exc))

    try:
        errors.extend(agents.validate_agent_configs())
    except Exception as exc:  # noqa: BLE001 - collect validation errors
        errors.append(f"invalid agent/MCP/skill config: {exc}")

    if cfg is not None:
        missing_splits = set(paths.SPLITS) - set(cfg["splits"])
        extra_splits = set(cfg["splits"]) - set(paths.SPLITS)
        if missing_splits:
            errors.append(f"config missing splits: {sorted(missing_splits)}")
        if extra_splits:
            errors.append(f"config has unknown splits: {sorted(extra_splits)}")

    if paths.TASKS.is_dir():
        unexpected = sorted(
            entry.name
            for entry in paths.TASKS.iterdir()
            if not entry.name.startswith(".")
            and entry.name != paths.MANIFEST.name
            and entry.name not in paths.SPLITS
        )
        if unexpected:
            errors.append(
                "unexpected entries under tasks/: " + ", ".join(unexpected[:20])
            )
    else:
        errors.append(f"missing tasks directory: {paths.TASKS}")

    rows_by_split: dict[str, list[dict]] = {}
    parse_errors = 0
    for split in paths.SPLITS:
        split_root = paths.split_dir(split)
        if not split_root.is_dir():
            errors.append(f"missing split directory: {split_root}")
            rows_by_split[split] = []
            continue
        rows: list[dict] = []
        for entry in sorted(split_root.iterdir(), key=lambda item: item.name):
            if entry.name.startswith("."):
                continue
            if not entry.is_dir():
                errors.append(f"{split}: unexpected entry: {entry.name}")
                continue
            try:
                document = dataset.read_task_document(entry)
                if cfg is None:
                    continue
                row = dataset.resolve_record(
                    document,
                    split,
                    cfg,
                    where=(entry.relative_to(paths.ROOT) / "task.json").as_posix(),
                )
            except Exception as exc:  # noqa: BLE001 - collect validation errors
                parse_errors += 1
                errors.append(str(exc))
                continue
            rows.append(row)
        rows_by_split[split] = rows

        for row in rows:
            task_id = row.get("id", "")
            if task_id in ids:
                errors.append(f"duplicate id across splits: {task_id}")
            ids.add(task_id)
            if row.get("split") != split:
                errors.append(
                    f"{task_id}: split field {row.get('split')!r} != {split!r}"
                )
            if BANNED.search(task_id):
                errors.append(f"{task_id}: banned token in id")

            verifier = row.get("verifier") or {}
            task_dir_meta = verifier.get("task_dir")
            task_dir = (
                paths.ROOT / task_dir_meta
                if task_dir_meta
                else paths.task_dir(split, task_id)
            )
            if not task_dir.is_dir():
                errors.append(f"{task_id}: missing task directory {task_dir}")
            script = verifier.get("script")
            if script and task_dir.is_dir():
                tests_dir = verifier.get("tests")
                base = task_dir / tests_dir if tests_dir else task_dir
                if not (base / script).is_file():
                    errors.append(
                        f"{task_id}: missing verifier script {base / script}"
                    )

            if row.get("runnable"):
                if row.get("compose"):
                    compose = paths.ROOT / row["compose"]
                    if not compose.is_file():
                        errors.append(f"{task_id}: missing compose {compose}")
                elif row.get("mode") != "comprehension":
                    errors.append(f"{task_id}: runnable task has no compose")
                for key in ("workspace", "initial_workspace"):
                    value = row.get(key)
                    if (
                        value
                        and not (paths.ROOT / value).is_dir()
                        and not (
                            allow_missing_heavy
                            and task_id.startswith("hqbd__heavy_")
                        )
                    ):
                        errors.append(f"{task_id}: missing {key} {value}")

            if row.get("mode") == "comprehension" and row.get("reference") is None:
                errors.append(f"{task_id}: comprehension task has no reference")

    if cfg is not None and parse_errors == 0 and paths.TASKS.is_dir():
        expected = manifest.manifest_from_rows(
            cfg, rows_by_split, config_path=cfg["path"]
        )
        if stored_manifest is not None and stored_manifest != expected:
            differing = sorted(
                key
                for key in set(stored_manifest) | set(expected)
                if stored_manifest.get(key) != expected.get(key)
            )
            errors.append(
                "manifest is stale or inconsistent with tasks/config "
                f"(differing field(s): {', '.join(differing)}); "
                "run `qbd manifest --write`"
            )

    if scan_traces:
        bases = [
            paths.TASKS,
            paths.RUNTIME,
            paths.CONFIG_FILE,
            paths.CONFIG_AGENTS,
            paths.CONFIG_MCP,
            paths.CONFIG_SKILLS,
        ]
        for base in bases:
            if not base.exists():
                continue
            candidates = [base] if base.is_file() else base.rglob("*")
            for path in candidates:
                relative = path.relative_to(paths.ROOT)
                if _is_legal(relative):
                    continue
                if BANNED.search(str(relative)):
                    errors.append(f"banned token in path: {relative}")
                if path.is_symlink():
                    if BANNED.search(str(path.readlink())):
                        errors.append(f"banned token in symlink target: {relative}")
                elif path.is_file() and _scan_text(path):
                    errors.append(f"banned token in file content: {relative}")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--skip-trace-scan",
        action="store_true",
        help="skip the slower content scan for removed upstream identifiers",
    )
    parser.add_argument(
        "--allow-missing-heavy",
        action="store_true",
        help="allow packaged releases built with WITH_HEAVY=0 (no heavy workspaces)",
    )
    args = parser.parse_args()
    errors = validate(
        scan_traces=not args.skip_trace_scan,
        allow_missing_heavy=args.allow_missing_heavy,
    )
    if errors:
        for error in errors[:100]:
            print(f"ERROR: {error}")
        if len(errors) > 100:
            print(f"... and {len(errors) - 100} more")
        return 1
    try:
        info = manifest.read_manifest()
        print(
            f"ok: {info['total']} tasks across {len(paths.SPLITS)} classes "
            f"({info['runnable_total']} runnable, "
            f"{info['non_runnable_total']} non-runnable)"
        )
    except Exception:
        print("ok")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
