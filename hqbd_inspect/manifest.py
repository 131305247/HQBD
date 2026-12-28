"""Build and read ``tasks/manifest.json`` from the task bundles."""

from __future__ import annotations

import hashlib
import json
import os
from collections import Counter
from pathlib import Path
from typing import Any

from . import dataset, paths


def _relative_path(path: str | Path) -> str:
    try:
        return Path(path).resolve().relative_to(paths.ROOT).as_posix()
    except ValueError:
        return os.path.relpath(str(path), paths.ROOT)


def manifest_from_rows(
    config: dict[str, Any],
    rows_by_split: dict[str, list[dict[str, Any]]],
    *,
    config_path: str | Path | None = None,
) -> dict[str, Any]:
    """Create the deterministic manifest for already-loaded effective rows."""
    split_info: dict[str, Any] = {}
    category_counts: Counter[str] = Counter()
    license_counts: Counter[str] = Counter()

    for split in paths.SPLITS:
        rows = rows_by_split.get(split, [])
        split_cfg = config["splits"].get(split) or {}
        categories = Counter(str(row.get("category")) for row in rows)
        licenses = Counter(str(row.get("license")) for row in rows)
        modes = Counter(str(row.get("mode")) for row in rows)
        runnable = sum(1 for row in rows if row.get("runnable"))
        category = (
            rows[0]["category"] if rows else split_cfg.get("category")
        )
        license_label = (
            rows[0]["license"] if rows else split_cfg.get("license")
        )
        split_info[split] = {
            "category": category,
            "license": license_label,
            "count": len(rows),
            "runnable_count": runnable,
            "non_runnable_count": len(rows) - runnable,
            "modes": dict(sorted(modes.items())),
        }
        category_counts.update(categories)
        license_counts.update(licenses)

    total = sum(info["count"] for info in split_info.values())
    runnable_total = sum(info["runnable_count"] for info in split_info.values())
    runnable_counts = Counter(
        {"true": runnable_total, "false": total - runnable_total}
    )
    cfg_file = Path(config_path or config["path"])
    cfg_bytes = cfg_file.read_bytes()
    return {
        "version": "0.2.3",
        "layout": "tasks/<split>/<id>/task.json",
        "runtime_config": {
            "path": _relative_path(cfg_file),
            "bytes": len(cfg_bytes),
            "sha256": hashlib.sha256(cfg_bytes).hexdigest(),
        },
        "total": total,
        "runnable_total": runnable_total,
        "non_runnable_total": total - runnable_total,
        "classification": {
            "dimensions": {
                "category": ["agent", "nonagent"],
                "license": ["commercial", "nocommercial"],
            },
            "by_category": dict(sorted(category_counts.items())),
            "by_license": dict(sorted(license_counts.items())),
            "by_runnable": dict(sorted(runnable_counts.items())),
            "four_categories": {
                split: split_info[split]["count"] for split in paths.SPLITS
            },
        },
        "splits": split_info,
    }


def build_manifest(config_path: str | Path | None = None) -> dict[str, Any]:
    config = dataset.load_dataset_config(config_path)
    rows_by_split = {
        split: dataset.load_split_rows(split, config=config)
        for split in paths.SPLITS
    }
    return manifest_from_rows(config, rows_by_split, config_path=config["path"])


def render_manifest(manifest: dict[str, Any]) -> str:
    return json.dumps(manifest, indent=2, sort_keys=True, ensure_ascii=False) + "\n"


def write_manifest(
    manifest: dict[str, Any] | None = None,
    path: str | Path | None = None,
) -> dict[str, Any]:
    manifest = manifest if manifest is not None else build_manifest()
    target = Path(path) if path is not None else paths.MANIFEST
    target.parent.mkdir(parents=True, exist_ok=True)
    tmp = target.with_name(target.name + ".tmp")
    tmp.write_text(render_manifest(manifest), encoding="utf-8")
    tmp.replace(target)
    return manifest


def read_manifest(path: str | Path | None = None) -> dict[str, Any]:
    target = Path(path) if path is not None else paths.MANIFEST
    return json.loads(target.read_text(encoding="utf-8"))
