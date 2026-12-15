#!/usr/bin/env python
"""Export `reasoning.txt` and `token_stats.json` from Inspect ``.eval`` logs."""

from __future__ import annotations

import argparse
from pathlib import Path

from hqbd_inspect import paths
from hqbd_inspect.export import export_files


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("logs", nargs="*", type=Path, help=".eval files (default: logs/)")
    args = parser.parse_args()
    files = args.logs or sorted(paths.LOGS.rglob("*.eval"))
    if not files:
        print(f"no .eval logs in {paths.LOGS}")
        return 1
    written = export_files(files)
    for path in written:
        print(path)
    print(f"exported {len(written)} files from {len(files)} log(s)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
