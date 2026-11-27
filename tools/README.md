# tools/

Build and validation tools for `hqbd_agent_oss_v0.2.0`.

| Tool | Purpose |
|---|---|
| `build_dataset.py` | Filter HQBD v0.1.0 into the 270-record agent-only release |
| `validate_dataset.py` | Independent check of counts, pointers, IDs, and hashes |
| `build_tasks.py` | Generate Harbor tasks for CVDP and HWE |
| `validate_tasks.py` | Check task layout and held-out material |

Harbor writes run results under `jobs/<job-name>/`; no separate score tool is
required for the release.

## Build

```bash
uv run --no-project python tools/build_dataset.py
uv run --no-project python tools/build_dataset.py --check
uv run --no-project python tools/validate_dataset.py
uv run --no-project --with pyyaml python tools/build_tasks.py --source both --force
uv run --no-project python tools/validate_tasks.py
```

Default source: `../HQBD_v0.1.0`. Override with `--source-root`.

`--strict-oss` excludes the six CVDP cases whose harness also references a
commercial EDA image (264 records instead of 270).

The build is deterministic: native lines are copied byte-for-byte, the index is
sorted-key JSONL, and `BUILD_MANIFEST.json` records every output hash.
