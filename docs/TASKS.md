# Harbor task layout

## CVDP (implemented)

`tools/build_tasks.py --source cvdp` writes 98 task directories:

```text
tasks/cvdp__<hqbd_id>/
├── task.toml
├── instruction.md
├── environment/              # uploaded to /code in the container
│   ├── docs/
│   ├── rtl/
│   └── verif/
└── tests/                    # held out from the agent
    ├── test.sh
    ├── run_services.sh
    ├── docker-compose.yml    # sanitized, OSS services only
    └── src/                  # original CVDP harness
```

`task.toml` uses the shared image `hqbd/cvdp-agent:v1` and `workdir = "/code"`.
Harbor uploads `environment/` into the workdir, so `/code/rtl/...` matches the
paths in each harness `.env`.

`tests/run_services.sh`:

1. creates `/logs/verifier/reward.txt` with 0;
2. symlinks `/src -> /tests/src`;
3. runs every retained open-source service in sequence;
4. writes 1 only when all services succeed.

Commercial `xrun` services and commercial harness Dockerfiles are dropped; a
sanitized compose is written for traceability.

Build the shared image first:

```bash
./scripts/build_cvdp_image.sh
```

## HWE (implemented)

`tools/build_tasks.py --source hwe` writes 172 task directories:

```text
tasks/hwe__<org>__<repo>__<pr>/
├── task.toml
├── instruction.md
├── environment/.keep
├── tests/
│   ├── test.sh
│   ├── tb_script.sh
│   ├── prepare_script.sh    # optional; provenance only (runs at image build)
│   ├── expected_tests.json
│   └── check_reward.py
└── solution/solve.sh        # fix_patch, oracle only
```

The verifier captures the agent diff, resets to the recorded baseline,
reapplies the diff, runs `tb_script.sh`, and checks that every expected
fail-to-pass test prints `PASS`. The baseline was prepared at image build time,
so the verifier does not re-run `prepare_script.sh`. This keeps scoring inside
Harbor and removes the need for a separate offline evaluator at runtime.

## Validation

```bash
uv run --no-project python tools/validate_tasks.py
```

Checks task layout, reward plumbing, commercial EDA references, and leakage of
`fix_patch` / `tb_script` / `test_patch` into agent-visible files.
