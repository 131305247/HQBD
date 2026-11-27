#!/usr/bin/env python
"""Build the HQBD agent-only, open-source-tool subset from HQBD v0.1.0.

Selection:
  * CVDP: task_subtype == "agentic", requires_eda_license == false,
          runnability_status == "cvdp_harness"
  * HWE:  runnability_status == "docker_image_published"

The release keeps both native formats unchanged and writes a new unified
index that points into the new native files. It never modifies the source
release.

Usage:
    python tools/build_dataset.py
    python tools/build_dataset.py --check
    python tools/build_dataset.py --strict-oss      # drop hybrid CVDP cases
"""

from __future__ import annotations

import argparse
import csv
import hashlib
import io
import json
import sys
from collections import Counter
from pathlib import Path
from typing import Any

RELEASE_VERSION = "0.2.0"
DATASET_NAME = "hqbd_agent_oss_v0.2.0"
INDEX_NAME = f"{DATASET_NAME}_unified_index.jsonl"
CVDP_NAME = "cvdp_agentic_oss.jsonl"
HWE_NAME = "hwe_published.jsonl"
ID_MAPPING = "ID_MAPPING.csv"
MANIFEST = "BUILD_MANIFEST.json"

CVDP_EXPECTED = 98
CVDP_STRICT_EXPECTED = 92
HWE_EXPECTED = 172
TOTAL_EXPECTED = CVDP_EXPECTED + HWE_EXPECTED


def repo_root() -> Path:
    return Path(__file__).resolve().parent.parent


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def read_jsonl(path: Path) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    with path.open(encoding="utf-8") as handle:
        for line in handle:
            line = line.strip()
            if line:
                rows.append(json.loads(line))
    return rows


def load_native(dataset_root: Path, row: dict[str, Any]) -> tuple[str, dict[str, Any]]:
    path = dataset_root / str(row["source_file"])
    line_no = int(row["source_line"])
    with path.open(encoding="utf-8") as handle:
        for index, line in enumerate(handle, start=1):
            if index == line_no:
                raw = line.rstrip("\n")
                return raw, json.loads(raw)
    raise ValueError(f"{path}:{line_no} not found")


def has_commercial_service(record: dict[str, Any]) -> bool:
    harness = record.get("harness") or {}
    return "__VERIF_EDA_IMAGE__" in str(harness.get("docker-compose.yml", ""))


def harness_flags(record: dict[str, Any]) -> list[str]:
    harness = record.get("harness") or {}
    compose = str(harness.get("docker-compose.yml", ""))
    flags: list[str] = []
    if "__VERIF_EDA_IMAGE__" in compose:
        flags.append("commercial_service")
    if "build:" in compose:
        flags.append("compose_build")
    if "src/test_runner.py" not in harness:
        nested = [k for k in harness if k.endswith("test_runner.py")]
        if nested:
            flags.append("nested_runner")
        else:
            flags.append("multi_runner")
    if not flags:
        flags.append("standard")
    return flags


def variant(flags: list[str]) -> str:
    for name in ("commercial_service", "compose_build", "nested_runner", "multi_runner"):
        if name in flags:
            return name
    return "standard"


def select(source_rows: list[dict[str, Any]], strict_oss: bool) -> list[dict[str, Any]]:
    selected: list[dict[str, Any]] = []
    for row in source_rows:
        if row.get("source") == "CVDP":
            if row.get("task_subtype") != "agentic":
                continue
            if row.get("requires_eda_license") is not False:
                continue
            if row.get("runnability_status") != "cvdp_harness":
                continue
            selected.append(row)
        elif row.get("source") == "HWE-bench":
            if row.get("runnability_status") != "docker_image_published":
                continue
            if row.get("requires_vcs") is True:
                continue
            selected.append(row)

    if strict_oss:
        kept = []
        for row in selected:
            if row.get("source") == "CVDP":
                _, native = load_native(Path(row["_dataset_root"]), row)
                if has_commercial_service(native):
                    continue
            kept.append(row)
        selected = kept
    return selected


def task_name(row: dict[str, Any]) -> str:
    if row.get("source") == "CVDP":
        return f"cvdp__{row['hqbd_id']}"
    native_id = str(row.get("native_id", ""))
    org_repo, number = native_id.split("#", 1)
    org, repo = org_repo.split("/", 1)
    return f"hwe__{org.lower()}__{repo.lower()}__{number}"


def build_index_row(
    row: dict[str, Any],
    raw: str,
    native: dict[str, Any],
    source_file: str,
    source_line: int,
) -> dict[str, Any]:
    out = {key: value for key, value in row.items() if not key.startswith("_")}
    out.update(
        {
            "release_version": RELEASE_VERSION,
            "source_file": source_file,
            "source_line": source_line,
            "agent_scope": "core",
            "executor": "harbor",
            "harbor_task": f"tasks/{task_name(row)}",
            "verifier": "cvdp_in_task" if row["source"] == "CVDP" else "hwe_offline",
            "native_record_sha256": sha256_bytes(raw.encode("utf-8")),
        }
    )
    if row["source"] == "CVDP":
        flags = harness_flags(native)
        out["harness_flags"] = flags
        out["harness_variant"] = variant(flags)
        out["has_commercial_service"] = "commercial_service" in flags
    else:
        out["prepare_script_available"] = bool(native.get("prepare_script"))
        out["f2p_tests"] = sorted((native.get("f2p_tests") or {}).keys())
    return out


def csv_bytes(rows: list[dict[str, Any]]) -> bytes:
    buffer = io.StringIO(newline="")
    writer = csv.writer(buffer, lineterminator="\n")
    writer.writerow(["hqbd_id", "source", "native_id", "source_file", "source_line", "harbor_task"])
    for row in rows:
        writer.writerow(
            [
                row["hqbd_id"],
                row["source"],
                row["native_id"],
                row["source_file"],
                row["source_line"],
                row["harbor_task"],
            ]
        )
    return buffer.getvalue().encode("utf-8")


def jsonl_bytes(rows: list[dict[str, Any]]) -> bytes:
    lines = [
        json.dumps(row, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
        for row in rows
    ]
    return ("\n".join(lines) + "\n").encode("utf-8")


def build(source_root: Path, strict_oss: bool) -> tuple[dict[str, bytes], dict[str, Any]]:
    dataset_root = source_root / "datasets" / "hqbd_v0.1.0"
    index_path = dataset_root / f"hqbd_v0.1.0_unified_index.jsonl"
    source_rows = read_jsonl(index_path)
    for row in source_rows:
        row["_dataset_root"] = str(dataset_root)

    selected = select(source_rows, strict_oss)
    cvdp = [r for r in selected if r["source"] == "CVDP"]
    hwe = [r for r in selected if r["source"] == "HWE-bench"]
    expected_cvdp = CVDP_STRICT_EXPECTED if strict_oss else CVDP_EXPECTED
    if (len(cvdp), len(hwe)) != (expected_cvdp, HWE_EXPECTED):
        raise SystemExit(
            f"unexpected selection: CVDP={len(cvdp)} HWE={len(hwe)}; "
            f"expected {expected_cvdp}/{HWE_EXPECTED}"
        )

    outputs: dict[str, bytes] = {}
    index_rows: list[dict[str, Any]] = []

    for filename, source, rows in ((CVDP_NAME, "CVDP", cvdp), (HWE_NAME, "HWE-bench", hwe)):
        native_lines: list[str] = []
        for line_no, row in enumerate(rows, start=1):
            raw, native = load_native(dataset_root, row)
            if str(native.get("id")) != str(row["hqbd_id"]):
                raise ValueError(
                    f"{row['hqbd_id']}: native id {native.get('id')!r} does not match"
                )
            native_lines.append(raw)
            index_rows.append(
                build_index_row(row, raw, native, filename, line_no)
            )
        outputs[filename] = ("\n".join(native_lines) + "\n").encode("utf-8")

    ids = [row["hqbd_id"] for row in index_rows]
    if len(ids) != len(set(ids)):
        raise ValueError("duplicate hqbd_id in selection")

    outputs[INDEX_NAME] = jsonl_bytes(index_rows)
    outputs[ID_MAPPING] = csv_bytes(index_rows)

    manifest = {
        "release_version": RELEASE_VERSION,
        "dataset": DATASET_NAME,
        "source_release": "hqbd_v0.1.0",
        "source_index_sha256": sha256_file(index_path),
        "filters": {
            "cvdp": {
                "task_subtype": "agentic",
                "requires_eda_license": False,
                "runnability_status": "cvdp_harness",
                "strict_oss": strict_oss,
            },
            "hwe": {
                "runnability_status": "docker_image_published",
                "requires_vcs": False,
            },
        },
        "counts": {
            "cvdp": len(cvdp),
            "hwe": len(hwe),
            "total": len(index_rows),
            "harness_variants": dict(
                Counter(
                    row.get("harness_variant", "n/a")
                    for row in index_rows
                    if row["source"] == "CVDP"
                )
            ),
        },
        "outputs": sorted(
            (
                {
                    "path": name,
                    "sha256": sha256_bytes(data),
                    "bytes": len(data),
                }
                for name, data in outputs.items()
            ),
            key=lambda item: item["path"],
        ),
    }
    outputs[MANIFEST] = (
        json.dumps(manifest, ensure_ascii=False, indent=2, sort_keys=True) + "\n"
    ).encode("utf-8")
    return outputs, manifest


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--source-root",
        type=Path,
        default=repo_root().parent / "HQBD_v0.1.0",
        help="HQBD v0.1.0 package root (default: sibling directory).",
    )
    parser.add_argument(
        "--out",
        type=Path,
        default=repo_root() / "datasets" / DATASET_NAME,
        help="Output dataset directory.",
    )
    parser.add_argument(
        "--strict-oss",
        action="store_true",
        help="Drop CVDP cases whose harness references a commercial EDA image.",
    )
    parser.add_argument(
        "--check",
        action="store_true",
        help="Rebuild in memory and compare with the existing output directory.",
    )
    args = parser.parse_args(argv)

    outputs, manifest = build(args.source_root, args.strict_oss)

    if args.check:
        problems = []
        for name, data in outputs.items():
            path = args.out / name
            if not path.is_file():
                problems.append(f"missing {path}")
            elif path.read_bytes() != data:
                problems.append(f"changed {path}")
        if problems:
            print("check failed:")
            for problem in problems:
                print(f"  - {problem}")
            return 1
        print(f"ok: {manifest['counts']}")
        return 0

    args.out.mkdir(parents=True, exist_ok=True)
    for name, data in outputs.items():
        (args.out / name).write_bytes(data)
    print(f"wrote {args.out}")
    print(json.dumps(manifest["counts"], ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
