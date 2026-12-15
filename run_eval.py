#!/usr/bin/env python
"""Run the v0.2.2 Inspect evaluation.

Examples (Docker access on this host is only granted to the ``docker`` group):

    sg docker -c 'cd .../v0.2.2 && .venv/bin/python run_eval.py --splits cvdp_agentic --limit 2'
    sg docker -c '... run_eval.py --splits hwe --ids hwe__chipsalliance__caliptra-rtl__1735'
"""

from __future__ import annotations

from hqbd_inspect.runner import main

if __name__ == "__main__":
    raise SystemExit(main())
