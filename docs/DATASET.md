# Dataset design

`hqbd_agent_oss_v0.2.0` is derived from HQBD v0.1.0 with two filters:

```text
CVDP: task_subtype == agentic
      requires_eda_license == false
      runnability_status == cvdp_harness
      -> 98

HWE:  runnability_status == docker_image_published
      -> 172

total: 270
```

The source release is read-only. The builder copies the selected native lines
byte-for-byte and writes a new index whose pointers refer to the new files.

## CVDP composition

| Harness variant | Cases | Meaning |
|---|---:|---|
| `standard` | 74 | root `src/.env` + `src/test_runner.py`, OSS image |
| `compose_build` | 16 | compose has `build: .`; Dockerfile adds no dependencies |
| `commercial_service` | 6 | compose also has an `xrun` service using `__VERIF_EDA_IMAGE__` |
| `multi_runner` | 1 | `event_storing`: two OSS services, both must pass |
| `nested_runner` | 1 | `poly_decimator`: runner and `.env` under `src/test_poly_decimator/` |

The six `commercial_service` cases can still be scored through their OSS
service. `build_dataset.py --strict-oss` excludes them, producing 92 CVDP and
264 total cases.

## HWE composition

| Repository | Cases |
|---|---:|
| OpenXiangShan/XiangShan | 54 |
| lowRISC/ibex | 35 |
| openhwgroup/cva6 | 35 |
| chipsalliance/rocket-chip | 32 |
| chipsalliance/caliptra-rtl | 16 |

All 172 have `fix_patch` and `tb_script`; 88 also have `prepare_script`. The
existing HWE Harbor adapter only collects `model_patch.diff` during the Harbor
run; resolved/unresolved is produced offline by
`hwe_bench.harness.evaluator`.

## Reconstruction rules

1. CVDP tasks must be generated from the harness compose, not from a fixed
   `src/test_runner.py` assumption.
2. Run only services whose image is `__OSS_SIM_IMAGE__`; drop
   `__VERIF_EDA_IMAGE__` and the license network.
3. Harness files go under `tests/`; context and initial patch files go under
   `environment/workspace/`.
4. HWE tasks first reuse the existing adapter output. `tb_script` and
   `prepare_script` remain held out so they can be moved into `tests/` for
   in-task scoring in a later phase.
5. A task is only valid when oracle returns reward 1 and nop returns reward 0.

## Known decisions

- Default release: 270 cases (includes six CVDP records with an optional
  commercial service).
- Strict OSS release: 264 cases (`--strict-oss`).
- Both sources are scored in-task: CVDP runs its harness services, HWE resets to
  base, reapplies the agent patch, and runs `tb_script.sh`.
- The 100 heavy agentic CVDP cases and 245 OpenTitan cases are out of scope.
