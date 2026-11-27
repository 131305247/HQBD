#!/usr/bin/env python
"""Validate the built hqbd_agent_oss_v0.2.0 dataset.

Checks counts, unique IDs, native pointers, native ID agreement, required
source fields, and BUILD_MANIFEST hashes. Read-only.

Usage:
    python tools/validate_dataset.py
    python tools/validate_dataset.py --strict-oss
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path
from typing import Any

DATASET_NAME = "hqbd_agent_oss_v0.2.0"
EXPECTED = {"cvdp": 98, "hwe": 172, "total": 270}
STRICT_EXPECTED = {"cvdp": 92, "hwe": 172, "total": 264}


def repo_root() -> Path:
    return Path(__file__).resolve().parent.parent


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def read_jsonl(path: Path) -> list[dict[str, Any]]:
    rows = []
    with path.open(encoding="utf-8") as handle:
        for line in handle:
            line = line.strip()
            if line:
                rows.append(json.loads(line))
    return rows


def native_line(dataset: Path, row: dict[str, Any]) -> str:
    path = dataset / str(row["source_file"])
    line_no = int(row["source_line"])
    with path.open(encoding="utf-8") as handle:
        for index, line in enumerate(handle, start=1):
            if index == line_no:
                return line.rstrip("\n")
    raise ValueError(f"{path}:{line_no} not found")


def validate(dataset: Path, strict_oss: bool) -> list[str]:
    errors: list[str] = []
    index_path = dataset / f"{DATASET_NAME}_unified_index.jsonl"
    manifest_path = dataset / "BUILD_MANIFEST.json"

    if not index_path.is_file():
        return [f"missing {index_path}"]
    if not manifest_path.is_file():
        return [f"missing {manifest_path}"]

    rows = read_jsonl(index_path)
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    expected = STRICT_EXPECTED if strict_oss else EXPECTED

    cvdp = [row for row in rows if row.get("source") == "CVDP"]
    hwe = [row for row in rows if row.get("source") == "HWE-bench"]
    counts = {"cvdp": len(cvdp), "hwe": len(hwe), "total": len(rows)}
    if counts != expected:
        errors.append(f"counts {counts} != expected {expected}")

    ids = [str(row.get("hqbd_id")) for row in rows]
    if len(ids) != len(set(ids)):
        errors.append("duplicate hqbd_id")

    for row in rows:
        hid = row.get("hqbd_id")
        try:
            raw = native_line(dataset, row)
            native = json.loads(raw)
        except (OSError, ValueError, KeyError) as exc:
            errors.append(f"{hid}: pointer failed: {exc}")
            continue
        if str(native.get("id")) != str(hid):
            errors.append(f"{hid}: native id {native.get('id')!r}")
        if row.get("source_file") not in ("cvdp_agentic_oss.jsonl", "hwe_published.jsonl"):
            errors.append(f"{hid}: unexpected source_file {row.get('source_file')!r}")
        if row.get("requires_vcs") is True:
            errors.append(f"{hid}: requires_vcs")
        if row.get("executor") != "harbor":
            errors.append(f"{hid}: executor != harbor")
        if not str(row.get("harbor_task", "")).startswith("tasks/"):
            errors.append(f"{hid}: bad harbor_task")

        if row.get("source") == "CVDP":
            harness = native.get("harness") or {}
            if not harness.get("docker-compose.yml"):
                errors.append(f"{hid}: missing docker-compose harness")
            if row.get("harness_variant") not in (
                "standard",
                "compose_build",
                "commercial_service",
                "multi_runner",
                "nested_runner",
            ):
                errors.append(f"{hid}: bad harness_variant")
            if strict_oss and row.get("has_commercial_service"):
                errors.append(f"{hid}: commercial service under --strict-oss")
        else:
            if not native.get("fix_patch"):
                errors.append(f"{hid}: missing fix_patch")
            if not native.get("tb_script"):
                errors.append(f"{hid}: missing tb_script")
            if not row.get("docker_image"):
                errors.append(f"{hid}: missing docker_image")
            if row.get("verifier") != "hwe_offline":
                errors.append(f"{hid}: HWE verifier should be hwe_offline")

    manifest_expected = STRICT_EXPECTED if strict_oss else EXPECTED
    if manifest.get("counts", {}).get("total") != manifest_expected["total"]:
        errors.append("manifest counts do not match requested mode")

    for output in manifest.get("outputs", []):
        path = dataset / str(output["path"])
        if not path.is_file():
            errors.append(f"missing output {path}")
            continue
        if sha256_file(path) != output.get("sha256"):
            errors.append(f"hash mismatch {path}")
        if path.stat().st_size != output.get("bytes"):
            errors.append(f"size mismatch {path}")

    return errors


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--dataset",
        type=Path,
        default=repo_root() / "datasets" / DATASET_NAME,
    )
    parser.add_argument("--strict-oss", action="store_true")
    args = parser.parse_args(argv)

    errors = validate(args.dataset, args.strict_oss)
    if errors:
        print("FAIL")
        for error in errors:
            print(f"  - {error}")
        return 1
    mode = "strict-oss" if args.strict_oss else "default"
    print(f"OK ({mode}): 270 cases, pointers and hashes valid" if not args.strict_oss
          else f"OK ({mode}): 264 cases, pointers and hashes valid")
    return 0


if __name__ == "__main__":
    sys.exit(main())
