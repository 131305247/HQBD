#!/usr/bin/env python
"""Build the v0.2.2 datasets.

All 1289 original tasks are registered in ``data/``.  Five splits (773 tasks)
are runnable on the OSS image; four splits (516 tasks) keep their instructions,
initial files and native harness but are marked ``runnable: false`` because
they need licensed Cadence EDA or Synopsys VCS.
"""

from __future__ import annotations

import argparse

from hqbd_inspect import paths
from hqbd_inspect.build import build_all


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--only",
        nargs="+",
        choices=list(paths.SPLITS),
        default=None,
        help="rebuild only these splits",
    )
    parser.add_argument(
        "--skip-heavy",
        action="store_true",
        help="skip cvdp_heavy and cvdp_heavy_eda (both clone heavy bundles)",
    )
    parser.add_argument("--limit", type=int, default=None, help="debug: cap rows per split")
    args = parser.parse_args()
    counts = build_all(args.only, skip_heavy=args.skip_heavy, limit=args.limit)
    print(counts)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
