# HQBD Agent OSS v0.2.0

Agent-only, open-source-tool subset derived from HQBD v0.1.0, intended to run
through a single Harbor task layout.

Setup, configuration, and commands: see [USAGE.md](USAGE.md).

## Scope

| Source | Cases | Selection |
|---|---:|---|
| CVDP v1.1.0 | 98 | `task_subtype=agentic`, `requires_eda_license=false`, `runnability_status=cvdp_harness` |
| HWE-bench | 172 | `runnability_status=docker_image_published` |
| **Total** | **270** | |

CVDP breakdown: 92 `no_commercial` + 6 `commercial` cases that do not require a
commercial EDA tool. Six of the 98 have an optional commercial `xrun` service in
their harness; only the open-source service is intended to run. Use
`--strict-oss` to drop those six (264 total).

Excluded: 612 CVDP non-agentic, 245 HWE OpenTitan local-build, 62 CVDP
agentic cases requiring commercial EDA, and 22 heavy agentic cases requiring
commercial EDA. The 100 heavy agentic cases are not part of this release.

## Status

Implemented:

- 270-record filtered dataset and unified index, reproducible via
  `tools/build_dataset.py --check`;
- 98 CVDP + 172 HWE Harbor task directories under `tasks/`;
- in-task verifiers for both sources: CVDP runs its cocotb/pytest services;
  HWE resets to the prepared baseline baked into the image, reapplies the
  agent patch, and runs the hidden `tb_script`;
- pinned, trimmed copies of the native evaluators under `evaluators/`;
- static validation for layout, reward plumbing, commercial EDA references,
  and evaluation-material leakage;
- root and dataset licenses, NOTICE, and Harbor job configs.

Verified end-to-end in this environment (Docker, Harbor 0.20.0):

- CVDP: the `nop` baseline scores 0, and a `claude-code` run on
  `cvdp__hqbd_agentic_64b66b_codec_0001` passed all 16 harness tests
  (reward 1, about 4.5 minutes);
- HWE: an oracle run on `hwe__lowrisc__ibex__1735` passed
  (`pmp_ifetch_flush ... PASS`, reward 1, about 34 seconds); the other 171
  HWE tasks and the HWE agent path have not been run;
- the 10-case comparison against the native evaluators has not been done.

```text
datasets/hqbd_agent_oss_v0.2.0/   # 270 records, built and verified
evaluators/                       # pinned CVDP/HWE evaluators
tasks/                            # 98 CVDP + 172 HWE Harbor tasks
tools/build_dataset.py            # build + --check
tools/build_tasks.py              # CVDP/HWE task generation
tools/validate_dataset.py         # dataset validation
tools/validate_tasks.py           # task layout and leakage checks
configs/hqbd.yaml                 # example job config; copy to hqbd.local.yaml
docs/RUNNING.md                   # run instructions
```

## Build

From this directory:

```bash
uv run --no-project python tools/build_dataset.py
uv run --no-project python tools/build_dataset.py --check
uv run --no-project python tools/validate_dataset.py
```

The default source is the sibling `../HQBD_v0.1.0` package. Use
`--source-root` for another location.

## Layout

```text
datasets/        # 270 native records + new unified index
evaluators/      # native CVDP/HWE evaluators (populated in the next phase)
harness/         # task test templates
tasks/           # generated Harbor tasks
tools/           # build, validate, parity, score, report
configs/         # example config (hqbd.local.yaml is gitignored)
scripts/         # image and smoke scripts
docs/            # design and run notes
tests/           # unit tests for the build tools
jobs/ runs/      # runtime output (ignored)
```

## Safety

`cvdp_agentic_oss.jsonl` and `hwe_published.jsonl` preserve native fields,
including HWE `fix_patch` and `tb_script`. Task generation must place those
under `solution/` and `tests/` only, never in `instruction.md` or the agent
workspace.

## Licensing

The release does not relicense upstream data. CVDP and HWE-bench keep their
original licenses and NOTICE files; HWE per-repository licenses remain
unverified in this snapshot.
