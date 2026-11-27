# hqbd_agent_oss_v0.2.0

Agent-only, open-source-tool subset of HQBD v0.1.0.

## Files

| File | Rows | Content |
|---|---:|---|
| `cvdp_agentic_oss.jsonl` | 98 | CVDP agentic records, native fields unchanged |
| `hwe_published.jsonl` | 172 | HWE-bench published-image records, native fields unchanged |
| `hqbd_agent_oss_v0.2.0_unified_index.jsonl` | 270 | New index; `source_file` + `source_line` point into this directory |
| `ID_MAPPING.csv` | 270 | HQBD ID to native pointer and Harbor task name |
| `BUILD_MANIFEST.json` | | Counts, filters, and SHA-256 of the outputs |
| `LICENSE`、`LICENSE-HWE-bench`、`NOTICE` | | Upstream license material |
| `licenses/upstream-repos.md` | | Per-repository license notes |

## Index fields added on top of v0.1.0

| Field | Meaning |
|---|---|
| `agent_scope` | `core` |
| `executor` | `harbor` |
| `harbor_task` | Relative task directory name |
| `verifier` | `cvdp_in_task` or `hwe_offline` |
| `native_record_sha256` | Hash of the exact native JSONL line |
| `harness_variant` | CVDP: `standard`, `compose_build`, `commercial_service`, `multi_runner`, `nested_runner` |
| `has_commercial_service` | CVDP: harness references `__VERIF_EDA_IMAGE__` |
| `prepare_script_available` | HWE: `prepare_script` is present |
| `f2p_tests` | HWE: fail-to-pass test names |

## Counts

```text
CVDP 98 = 74 standard + 16 compose_build + 6 commercial_service
        + 1 multi_runner + 1 nested_runner
HWE  172 = XiangShan 54, ibex 35, cva6 35, rocket-chip 32, caliptra 16
```

The six `commercial_service` cases keep an open-source service and an optional
commercial `xrun` service. Task generation must run only the open-source
service. `build_dataset.py --strict-oss` excludes them entirely.

## Do not edit

Treat this directory as a build output. Change the builder or add a new release
version instead; rerun `build_dataset.py --check` to confirm reproducibility.
