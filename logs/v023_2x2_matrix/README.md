# v0.2.3 2×2 Agent 矩阵测试结果

测试日期：2026-12-25。使用 10 种内置 agent 在 4 道 agent 题上运行。

目录说明：

- `agentic_codec_bst/`：`hqbd__agentic_64b66b_codec_0001`、`hqbd__agentic_binary_search_tree_algorithms_0001`
- `ibex_1735/`：`hqbd__lowrisc__ibex__1735`
- `ibex_1229/`：`hqbd__lowrisc__ibex__1229`
- 每个 `<agent>/` 下是 Inspect `.eval` 日志；`_logs/` 下是运行过程日志
- `failed_attempts_*` 与 `_smoke_test_antigravity_patch/` 为调试/重试记录
- 公开快照中模型标识已脱敏为 `configured-model`，原上游数据集分组目录名已统一改为 HQBD 任务名

通过率（每格为该题 harness 得分）：

| Agent | 64b66b codec | binary search tree | ibex 1735 | ibex 1229 |
|---|---:|---:|---:|---:|
| hqbd | 1 | 0 | — | 1 |
| claude-code | 1 | 1 | 1 | 0 |
| codex | 1 | 1 | 1 | 1 |
| gemini-cli | 1 | 1 | 1 | 1 |
| deepseek-harness | 1 | 1 | 1 | 0 |
| kimi-code | 1 | 1 | 1 | 0 |
| opencode | 1 | 1 | 1 | 1 |
| mini-swe-agent | 1 | 1 | — | 1 |
| pi | 1 | 0 | 1 | 1 |
| antigravity | 1 | 1 | 0 | 0 |

`—` 表示该次运行未产生有效评分（详见对应 `.eval` 与 `_logs/`）。
