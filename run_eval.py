#!/usr/bin/env python
"""Compatibility wrapper for `qbd run` (v0.2.3 Inspect evaluation).

Examples (Docker access on this host is only granted to the ``docker`` group):

    sg docker -c 'cd .../v0.2.3 && ./qbd run --split agent_nocommercial --limit 2'
    sg docker -c '... ./qbd run --split agent_nocommercial --task hqbd__chipsalliance__caliptra-rtl__1735'
"""

from __future__ import annotations

from hqbd_inspect.runner import main

if __name__ == "__main__":
    raise SystemExit(main())
