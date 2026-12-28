# HQBD v0.2.3 — On Inspect AI

HQBD 是一个面向数字硬件/EDA 任务的评测数据集与 Inspect AI 接线包。v0.2.3
把全部题目按两个独立维度划分为四类，共 **1289 道**，其中 **764 道可在
开源工具链上运行**，**525 道已登记并保留材料，但需要商业工具链**。

## 两维四类

- **category**：`agent` 或 `nonagent`
- **license**：`commercial` 或 `nocommercial`（沿用上游数据集的
  commercial/no-commercial 划分口径）

| 类（split） | 总数 | 可运行 | 非运行 | 执行方式 |
|---|---:|---:|---:|---|
| `agent_nocommercial` | 584 | 339 | 245 | agent 循环（245 道 OpenTitan 需 VCS） |
| `agent_commercial` | 93 | 0 | 93 | agent 循环（需商业 EDA 许可） |
| `nonagent_nocommercial` | 425 | 425 | 0 | 302 道单次生成 + 123 道代码理解 |
| `nonagent_commercial` | 187 | 0 | 187 | 单次生成（需商业 EDA 许可） |
| **合计** | **1289** | **764** | **525** | |

## 目录结构

```text
v0.2.3/
├── qbd                    # 统一 CLI：跑题、换 agent/API、增删题、校验
├── config/
│   ├── hqbd.yaml          # 统一运行/评分配置 + 默认 agent 与 API profile 名
│   ├── hqbd.example.yaml  # gateway/profile 模板
│   ├── hqbd.local.yaml    # 本地凭证（gitignored，凭证只放这里）
│   ├── agents/<name>.yaml # 一个 agent 一份配置（内置 + 自定义）
│   ├── mcp/<name>.yaml    # 一个 MCP server 一份配置
│   ├── skills/<name>.yaml # 一个 skill 一份配置
│   └── README.md          # 以上三类配置的字段说明
├── tasks/
│   ├── manifest.json      # 当前任务数量、分类统计、配置指纹
│   ├── agent_nocommercial/<id>/
│   │   ├── task.json      # 题目内容 + 可选 runtime 覆盖
│   │   ├── tests/         # 隐藏测试（test.sh 等）
│   │   ├── compose.yaml   # 可选的题目专属 compose
│   │   └── environment/…  # 原有题面/初始文件
│   ├── agent_commercial/…
│   ├── nonagent_nocommercial/…
│   └── nonagent_commercial/…
├── runtime/
│   ├── compose/runtime.yaml
│   ├── docker/            # hqbd/agent-runtime:v1 构建配方
│   └── workspaces/        # heavy 题的 base/mutable 初始工作区
├── hqbd_inspect/          # Inspect 接线（tasks/dataset/agents/solvers/scorers/runner/cli）
├── doc/                   # 使用说明、版本说明、Harbor/Inspect 对比
├── logs/  runs/           # 评测日志与产物（除已发布结果快照外 gitignored）
├── LICENSE / NOTICE / THIRD_PARTY_NOTICES/
├── validate_dataset.py    # 校验器（qbd check 的底层实现）
├── package_release.sh     # 打包并做逐项校验
├── run_eval.py / run_inspect.py   # 兼容入口
└── summarize.py / export_details.py
```

本分支附带一次 v0.2.3 2×2 矩阵测试结果：`logs/v023_2x2_matrix/`（10 种
agent × 4 道 agent 题，索引见其 `README.md`）与 `runs/agent_nocommercial/`
（单题产物）。

## 任务包格式

每个题目是 `tasks/<split>/<id>/` 下的一个自包含目录。`task.json` 只保存题目
内容：

- `id`、`prompt`、`context`、`output_files`、`reference`、`case_id`
- 可选 `runtime`：该题的运行配置覆盖，例如
  `{"verifier": {"services": 2}}`、`{"compose": "...", "workdir": "..."}`，
  或 `{"profile": "issue", ...}`

运行/评分配置统一在 `config/hqbd.yaml` 的 `dataset:` 下：

- `defaults`：全局默认运行字段
- `profiles`：可复用 profile（支持 `extends`），如 `runtime`、`heavy`、
  `issue`、`comprehension`、`missing_vcs`、`licensed_eda`、`heavy_eda`
- `splits`：四类的 `category` / `license` / 默认 `mode` 与默认 profile
- `rules`：按 split 配置的正则规则（首个匹配生效），推导 heavy、issue、
  OpenTitan/VCS、comprehension 等约定

加载顺序：

```text
defaults -> split profile -> split 字段 -> 首个匹配 rule
         -> task runtime profile -> task runtime 字段
```

支持 `{id}`、`{split}`、`{category}`、`{license}`、`{mode}` 以及规则正则组
（如 `{org}`、`{repo}`、`{pr}`）占位符。`verifier.task_dir` 默认推导为
`tasks/<split>/<id>`。`runnable: false` 的题仍保留完整任务包，但
`build_task()` 与 runner 不会执行它们。

`nonagent_nocommercial` 同时包含 `mode: nonagent`（单次生成）和
`mode: comprehension`（代码理解），由 solver/scorer 按 sample 自动分发。

## 快速开始

```bash
cd <path>/v0.2.3

./qbd list                         # 四类概览
./qbd list --split agent_nocommercial --limit 10
./qbd show hqbd__agentic_64b66b_codec_0001
./qbd check                        # 结构/路径/轨迹校验（qbd check --skip-trace-scan 更快）
```

运行评测（Docker 权限用 `sg docker -c '...'`）：

```bash
sg docker -c 'cd <path>/v0.2.3 && \
  ./qbd run --split agent_nocommercial --task hqbd__agentic_64b66b_codec_0001'

# 全部可运行题（两个 commercial 类会被提示并跳过）
sg docker -c 'cd <path>/v0.2.3 && \
  ./qbd run --max-sandboxes 4 --max-connections 1'
```

`qbd run` 与 `run_eval.py` 参数兼容，并额外接受 `--split`（单数）和可重复的
`--task ID` 别名。常用参数：

```text
--splits / --split <name...>   四类之一或 all（默认 all）
--ids / --task <id...>         只跑指定题目
--limit N                      每个类取前 N 条
--log-dir PATH                 .eval 输出目录（默认 logs/）
--max-sandboxes N              并发容器数（默认 8）
--max-connections N            并发模型连接数（默认 8）
--retry-on-error N             瞬时错误重试次数（默认 2）
--agent NAME                   选择 agent（默认取 config/hqbd.yaml 的 agent）
--agent-arg KEY=VALUE          传给 agent 工厂的参数，可重复
--profile NAME                 选择 config/hqbd.local.yaml 中的模型/API profile
--model NAME                   覆盖任务模型
--judge-model NAME             覆盖 comprehension judge 模型
--list-agents / --list-profiles / --list-splits
```

### 切换 agent / API

- 查看可用 agent：`./qbd agents`
- 查看已配置的模型/API profile：`./qbd profiles`（不打印凭证）
- 临时切换：`./qbd run --agent claude-code --profile <name> ...`
  （`--agent` 只作用于 agent 类题目）
- 修改默认值：

```bash
./qbd config show
./qbd config set-agent claude-code   # 写入 config/hqbd.yaml 并刷新 manifest 指纹
./qbd config set-profile <name>      # 写入 config/hqbd.local.yaml，或 none = 第一个
```

### 按文件管理 agent / MCP / Skill

所有 agent、MCP server、skill 都是 `config/` 下的独立文件，一个条目一个文件；
删掉文件就删掉该条目。也有对应 CLI：

```bash
./qbd agents                         # 列出 config/agents/*.yaml
./qbd add-agent my-agent --builtin hqbd --mcp my-mcp --skill my-skill
./qbd remove-agent my-agent --yes

./qbd mcp                            # 列出 config/mcp/*.yaml
./qbd add-mcp my-mcp --type stdio --command npx --arg -y --arg <pkg>
./qbd remove-mcp my-mcp --yes

./qbd skills                         # 列出 config/skills/*.yaml
./qbd add-skill my-skill --description "..." --instructions "..."
./qbd add-skill my-skill --path skills/my-skill
./qbd remove-skill my-skill --yes
```

agent 文件的 `mcp` / `skills` 字段引用对应文件名即可接入。内置 agent 中
`hqbd`、`claude-code`、`codex`、`gemini-cli`、`deepseek-harness`、`kimi-code`、
`opencode` 同时支持 MCP 和 Skill；`antigravity` 支持 MCP，`pi` 支持 Skill，
`mini-swe-agent` 都不支持。自定义 agent 文件示例：

```yaml
# config/agents/my-agent.yaml
type: custom
factory: ./my_agent.py@create_solver
description: My custom agent
args: {timeout: 3600}
mcp: [my-mcp]
skills: [my-skill]
```

字段、MCP（stdio/http/sse，`${VAR}` 环境变量引用）和 Skill（目录或内联）的
完整写法见 [`config/README.md`](config/README.md)。凭证仍只放在
`config/hqbd.local.yaml`；普通配置文件里用 `${VAR}` 引用环境变量。

凭证只允许放在 gitignored 的 `config/hqbd.local.yaml`：复制
`config/hqbd.example.yaml` 后填写模型与 gateway/profile。runner 不打印 token，
也不把凭证写入日志。`config/*.local.yaml` 已被 `.gitignore` 忽略。

## 增删题目

### 添加题目

准备一个“题目包”目录（可以放在任何位置）：

```text
my-task/
├── task.json          # 必填：id、prompt、context、output_files、reference、case_id
├── tests/test.sh      # 默认 verifier（runnable 的非 comprehension 题需要）
├── compose.yaml       # 可选：题目专属 compose
└── ...                # 可选：environment/、instruction.md 等
```

然后：

```bash
./qbd add ./my-task --split agent_nocommercial
./qbd show <id>
./qbd check
```

- `--id NEW_ID` 可在复制时覆盖题目 id；`--force` 替换已存在的同 id 题目。
- 默认使用 split 的 profile（普通 agent 题为共享 `runtime/compose/runtime.yaml`）。
  如需题目自带 compose，可在 `task.json` 的 `runtime` 中设置
  `{"compose": "tasks/<split>/<id>/compose.yaml", "workdir": "/code"}`，或使用
  已有 profile / 在 `config/hqbd.yaml` 里加规则。
- `qbd add` 会校验题目、更新 `tasks/manifest.json` 并运行无 trace scan 的全量
  结构校验；失败会自动回滚。

### 删除题目

```bash
./qbd remove <id> --yes
# 如果同一 id 出现在多个 split，指定 --split
```

删除会移除 `tasks/<split>/<id>/` 并刷新 manifest。重型题的
`runtime/workspaces/` 不会自动删除，可按需手动清理。

## Agent 与模型

内置 agent 全部来自官方组件，可用 `./qbd agents` 查看：

| 名称 | 官方实现 | 说明 |
|---|---|---|
| `hqbd` | `inspect_ai.agent.react()` | `bash` + `text_editor` + `submit`，无预算 |
| `claude-code` | `inspect_swe.claude_code()` | `bypassPermissions`，禁用 WebSearch/WebFetch |
| `codex` | `inspect_swe.codex_cli()` | 禁用 web search，full-access |
| `gemini-cli`、`deepseek-harness`、`kimi-code`、`opencode`、`mini-swe-agent`、`pi`、`antigravity` | 对应 `inspect_swe.*` | 透传官方默认参数 |

每个内置 agent 已有一份 `config/agents/<name>.yaml`，可以直接改参数、挂载
MCP/skill，也可以删掉不用的 agent 文件。自定义 agent 可以写到
`config/agents/<name>.yaml`（推荐，支持持久化参数与 MCP/skill），也可以临时用
import path 或文件工厂：

```bash
./qbd run --split agent_nocommercial --agent my-agent
./qbd run --split agent_nocommercial \
  --agent mypkg.myagent:create_solver --agent-arg timeout=3600
./qbd run --split agent_nocommercial \
  --agent ./my_agent.py@create_solver --agent-arg key=value
```

自定义工厂返回 `Solver`、`Agent` 或其列表。`--agent-arg` 只解析标量（字符串、
整数、浮点、布尔、null），会覆盖 agent 文件里的 `args`。CLI agent 的模型默认
使用当前任务模型，也可传 `--agent-arg model=<model>`。

## 官方 Inspect CLI

```bash
sg docker -c 'cd <path>/v0.2.3 && .venv/bin/python run_inspect.py eval \
  hqbd_inspect/official.py@agent_nocommercial -T agent=claude-code \
  --limit 1 --display plain'
```

可用 `@task`：`agent_nocommercial`、`agent_commercial`、
`nonagent_nocommercial`、`nonagent_commercial`；可用 `@solver`：
`hqbd_agent`、`hqbd_react_agent`、`hqbd_claude_code_agent`、
`hqbd_codex_agent`。商业类任务当前没有可运行 sample，直接选择时报错属预期。

## 评分与输出

- **agent / nonagent 生成题**：把 `tasks/<split>/<id>/tests/` 上传到容器
  `/tests`，执行 `bash /tests/test.sh`，读取 `/logs/verifier/reward.txt`，
  `reward >= 1` 记 1 分，否则 0 分。
- **comprehension 题**：`cid006`/`cid008` 用 BLEU-2（阈值 0.40）；
  `cid009`/`cid010` 用 LLM judge（阈值 0.70）。

Inspect 日志写入 `logs/<timestamp>_hqbd-<split>_<run-id>.eval`。每题产物写入
`runs/<split>/<id>/`：`prompt.txt`、`trajectory.txt`、`reasoning.txt`、
`token_stats.json`、`completion.txt`、`output/`、`extraction.json`、
`judge.txt`、`model.patch`、`verify.log`、`reward.txt`、`final/`。

```bash
./qbd run --list-splits
PYTHONPATH=. .venv/bin/python summarize.py
PYTHONPATH=. .venv/bin/python export_details.py
```

## 校验与打包

```bash
./qbd check
./qbd manifest --write            # 改过 tasks/ 或 config/hqbd.yaml 后可重建 manifest
bash package_release.sh
WITH_HEAVY=0 bash package_release.sh   # 跳过重型 workspaces 的轻量发布
```

`qbd check` 校验任务包 `task.json`、题目 id 唯一性、tests/verifier/
compose/workspace 路径、`config/agents` / `config/mcp` / `config/skills` 配置、
manifest 与 config 指纹，并确认发布正文和路径中不残留上游数据集标识（`LICENSE`、`NOTICE` 与 `THIRD_PARTY_NOTICES/` 中的法定归属
文本除外）。校验不再硬编码 1289/各分类数量；数量以 `tasks/` 与 manifest 实际
内容为准。

## 许可

本包采用分层许可：HQBD 集成代码（评测脚本、task 定义、Dockerfile 与文档）
以 Apache License 2.0 提供；题目数据与材料沿用上游数据集许可，包含
CC BY 4.0、Apache License 2.0 及第三方组件各自的许可。完整条款与上游归属
见根目录 `LICENSE`、`NOTICE` 和 `THIRD_PARTY_NOTICES/`。
