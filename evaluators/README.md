# evaluators/

Pinned copies of the native evaluators, trimmed for this release. They are used
for task generation, oracle/nop checks, and parity comparisons; Harbor tasks
carry their own test assets at runtime.

```text
evaluators/
├── cvdp/                     # CVDP runner (from HQBD v0.1.0)
│   ├── run_benchmark.py
│   ├── src/
│   ├── docker/Dockerfile.sim
│   ├── requirements.txt
│   └── .env.example
└── hwe/                      # HWE harness (from HQBD v0.1.0)
    ├── hwe_bench/
    ├── scripts/
    ├── deps/harbor/
    ├── pyproject.toml
    └── uv.lock
```

Excluded: `.venv`, `.env`, `docker/_sources`, `example_dataset`, local work
directories, and Python caches. The CVDP simulator sources are not vendored;
build the shared image from `nvidia/cvdp-sim:v1.0.0` instead.

## Use

```bash
# CVDP native comparison
uv run --no-project --with-requirements evaluators/cvdp/requirements.txt \
  python evaluators/cvdp/run_benchmark.py -f <native-subset>.jsonl ...

# HWE harness
uv sync --project evaluators/hwe
uv tool install --editable ./evaluators/hwe/deps/harbor --force
```

The generated `tasks/` do not reference `evaluators/` at runtime.
