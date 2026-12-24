# HQBD v0.2.3 — CVDP + HWE on Inspect AI

把 CVDP v1.1.0 和 HWE-bench 两套数据统一成 Inspect AI 的 `Task` / `Sample`，
每个 sample 一个独立容器，评分在容器销毁前完成。**没有加任何 `message_limit`、
`token_limit`、`time_limit` 或 `working_limit`**。

v0.2.3 走官方 Inspect 路线：原生 agent 使用 `inspect_ai.agent.react()`，外部
编程 agent 使用官方 `inspect-swe` 包（`claude_code()`、`codex_cli()` 等），
并提供标准 `inspect eval hqbd_inspect/official.py@<task>` 入口。

## 包含的题目

两套原始数据集共 **1289 道，全部登记、分类并写入 `data/`**。其中 **764 道**
可以在本包的 OSS 工具链上运行；其余 **525 道**保留题面、可获得的初始文件和
原生 harness，但需要 licensed EDA 或 VCS，默认 runner 不会执行。OpenTitan
没有发布镜像，因此只保留题面和测试 harness，仓库需另行准备。

### 可运行（764）

| split | 数量 | 任务类型 | 执行方式 | sandbox |
|---|---:|---|---|---|
| `cvdp_agentic` | 92 | agentic code generation | agent（bash + text_editor） | Sample 级，统一个 `compose/cvdp.yaml`（Inspect 去重） |
| `hwe` | 172 | issue resolution | agent | Sample 级，每题一个 `ghcr.io/pku-liang/...` 镜像 |
| `cvdp_nonagentic` | 302 | non-agentic code generation | 单次模型调用，无工具 | Task 级，统一 `hqbd/cvdp-agent:v1` |
| `cvdp_comprehension` | 123 | code comprehension | 单次模型调用，无工具 | 无 sandbox |
| `cvdp_heavy` | 75 | heavy agentic code generation | agent | Sample 级，每题一个 compose（base 只读 + `/code` 可写） |
| **合计** | **764** | | | |

### 已登记、当前不可运行（525）

| split | 数量 | 任务类型 | 所需工具链 | 保留内容 |
|---|---:|---|---|---|
| `cvdp_agentic_eda` | 68 | agentic code generation | Cadence Xcelium + IMC | `instruction.md`、`environment/`、`tests/native/` |
| `cvdp_nonagentic_eda` | 187 | non-agentic code generation | Cadence Xcelium + IMC | 同上 |
| `cvdp_heavy_eda` | 25 | heavy agentic code generation | Cadence Xcelium + IMC | `instruction.md`、`tests/native/`、`workspaces/heavy_base_eda/` |
| `hwe_opentitan` | 245 | issue resolution | Synopsys VCS | `instruction.md`、`tests/`（`test.sh`、`tb_script.sh`、检查器） |
| **合计** | **525** | | | |

注：`cvdp_agentic_eda` / `cvdp_heavy_eda` 中有 7 + 2 道原 commercial 题同时含 OSS
service；为保持与原始 `*_commercial.jsonl` / `*_no_commercial.jsonl` 的题量一致，
仍保留在 EDA split，默认 runner 不执行。

每条 JSONL 记录都带统一分类字段：`task_type`、`execution`、`toolchain`
（`oss` / `licensed_eda` / `vcs` / `none`）、`runnable`、`commercial`、
`difficulty`、`category_id` 和 `requirements`。`data/manifest.json` 另有
`classification` 汇总和逐 split 说明。运行 `run_eval.py --list-splits` 可打印
全部 9 个 split 的数量、类型和可运行标记。

## 目录

```
v0.2.3/
  hqbd_inspect/
    paths.py       路径常量
    build.py       从 v0.2.0 任务目录 + 原版 JSONL 生成 data/*.jsonl 和 materials/
    harness.py     把 CVDP 的 compose verifier 转成容器内 shell 脚本
    tasks.py       Task / Sample 定义
    agents.py      agent 注册表/工厂（官方 react()、inspect-swe、自定义导入）
    official.py    官方 Inspect @task / @solver 入口
    solvers.py     prompt 设置、nonagent、comprehension、轨迹导出
    scorers.py     harness 评分 + BLEU/LLM judge 评分
    metrics.py     与 CVDP subjective.py 一致的 BLEU-2 / ROUGE-2
    runner.py      gateway 配置 + Inspect eval()
  build_dataset.py 生成数据（一次性）
  run_eval.py      运行评测（HQBD 包装，支持多 split/profile）
  run_inspect.py   官方 inspect CLI 启动器（加载 gateway 凭证后 exec inspect）
  summarize.py     汇总 .eval 日志
  package_release.sh 生成干净的可迁移发布目录
  data/            9 个 split 的 JSONL + manifest.json
  materials/       每题的 environment/ 和隐藏 tests/（含 525 道非运行题的原生 harness）
  compose/         cvdp.yaml、hwe/*.yaml、heavy/*.yaml（均为相对路径）
  workspaces/      heavy 的 base/mutable，以及 heavy_base_eda/（25 道 EDA heavy 初始树）
  configs/         hqbd.example.yaml（复制为 hqbd.local.yaml 后填 token）
  docker/          hqbd/cvdp-agent:v1 的 Dockerfile 和构建脚本
  logs/            Inspect .eval 日志
  runs/            每题的 prompt、completion、patch、verifier log
  doc/             使用说明、版本迭代说明、Harbor 与 Inspect 对比
```

详细文档：

- [doc/使用说明.md](doc/使用说明.md)：题目构成、目录、环境、运行、评分和输出；
- [doc/版本迭代说明.md](doc/版本迭代说明.md)：v0.2.0 → v0.2.1 → v0.2.2 → v0.2.3 的演进、
  修复记录和已知限制；
- [doc/Harbor与Inspect对比.md](doc/Harbor与Inspect对比.md)：两套框架的定位、
  抽象、能力边界，以及 Inspect 能否取代 Harbor。

## 构建

```bash
cd .../v0.2.3
PYTHONPATH=. .venv/bin/python build_dataset.py
```

只重建某些 split：

```bash
PYTHONPATH=. ... build_dataset.py --only cvdp_agentic hwe
PYTHONPATH=. ... build_dataset.py --skip-heavy
```

构建结果：

- `data/<split>.jsonl`（9 个）：每行一个 sample，包含 `prompt`、`context`、
  `output_files`、`verifier`、`workspace` 以及 `task_type`/`toolchain`/
  `runnable`/`commercial` 等分类字段；
- `materials/<split>/<id>/`：agent/nonagent 的初始文件和隐藏 `tests/`；EDA 题保留
  原生 harness 在 `tests/native/`，OpenTitan 题保留 `tests/test.sh` 等；
- `compose/hwe/<id>.yaml`、`compose/heavy/<id>.yaml`；
- `workspaces/heavy_base/<id>/`（只读 base）、`workspaces/heavy/<id>/`（可写），
  以及 `workspaces/heavy_base_eda/<id>/`（25 道 EDA heavy 的初始树）。

## 运行

本机 Docker 只对 `docker` 组开放，所有命令都要走 `sg docker`：

```bash
sg docker -c 'cd .../v0.2.3 && PYTHONPATH=. .venv/bin/python \
  run_eval.py --splits cvdp_agentic --limit 2 --max-sandboxes 2'

# 指定题目
sg docker -c '... run_eval.py --splits hwe \
  --ids hwe__lowrisc__ibex__1735'

# 查看全部 9 个 split 的数量、类型和可运行标记
PYTHONPATH=. ... python run_eval.py --list-splits
```

`--splits` 默认只选 5 个可运行 split；`--splits all` 会展开到 9 个，打印被跳过
的 4 个非运行 split，然后只执行其中可运行的 5 个。直接指定
`--splits hwe_opentitan` 会明确报错，不会静默降级成空跑。

模型和 gateway 从 `configs/hqbd.local.yaml` 读取（没有该文件时回退到
`HQBD_agent_oss_v0.2.0/configs/hqbd.local.yaml`）：`agents:` 下每个带 `name`
的条目是一个模型/API profile，也可用 `models:` 映射。首次使用先
`cp configs/hqbd.example.yaml configs/hqbd.local.yaml` 并填入凭证。runner 把
配置中的 `env` 注入环境变量，不打印、不写日志。`--config` 换配置文件，
`--profile NAME` 选择 profile，`--model NAME` 覆盖模型名，
`--judge-model NAME` 单独覆盖 comprehension 的 judge 模型；
`--list-profiles` 只列出 profile 和模型名。

### Agent 与模型选择

v0.2.3 全部使用官方 agent 组件，并保留两种调用方式：

1. **HQBD 包装器 `run_eval.py`**（一次可跑多个 split，自动导出 reasoning/token）：

```bash
# 官方 react()：bash + text_editor + submit（默认）
run_eval.py --splits cvdp_agentic --agent hqbd

# 官方 inspect-swe Claude Code CLI
run_eval.py --splits cvdp_agentic --agent claude-code

# 官方 inspect-swe Codex CLI
run_eval.py --splits cvdp_agentic --agent codex

# 自定义 agent 工厂：返回 Solver、Agent 或它们的列表
run_eval.py --splits cvdp_agentic \
  --agent mypkg.myagent:create_solver --agent-arg key=value
run_eval.py --splits cvdp_agentic \
  --agent ./my_agent.py@create_solver --agent-arg key=value

run_eval.py --list-agents
run_eval.py --list-profiles
```

2. **官方 `inspect` CLI**（通过 `run_inspect.py` 注入本地 gateway 凭证）：

```bash
sg docker -c 'cd .../v0.2.3 && .venv/bin/python run_inspect.py eval \
  hqbd_inspect/official.py@cvdp_agentic -T agent=hqbd \
  --model anthropic/<gateway-model> --limit 1 --max-tokens 64000 \
  --sandbox-prebuilt --display plain'

# 或使用官方 --solver 选择 agent 链
... run_inspect.py eval hqbd_inspect/official.py@cvdp_agentic \
  --solver hqbd_inspect/official.py@hqbd_claude_code_agent
```

内置 agent：

| 名称 | 官方实现 | 预设 |
|---|---|---|
| `hqbd` | `inspect_ai.agent.react()` | `bash(timeout=600)` + `text_editor` + `submit(answer_only=True)`，`attempts=1`，`truncation="disabled"` |
| `claude-code` | `inspect_swe.claude_code()` | `permission_mode="bypassPermissions"`，禁用 WebSearch/WebFetch，`version="auto"` |
| `codex` | `inspect_swe.codex_cli()` | `web_search="disabled"`，`sandbox_mode="danger-full-access"`，`approval_policy="never"` |
| `gemini-cli` | `inspect_swe.gemini_cli()` | `web_search=False` |
| `deepseek-harness` / `kimi-code` / `opencode` / `mini-swe-agent` / `pi` | 对应 `inspect_swe.*` | `attempts=1` |
| `antigravity` | `inspect_swe.antigravity()` | 使用官方默认 |

`--agent` 只作用于 agentic split（`cvdp_agentic`、`hwe`、`cvdp_heavy`）；
`cvdp_nonagentic` 和 `cvdp_comprehension` 仍是单次模型调用。`--agent-arg`
按字符串/整数/浮点/布尔/null 解析后传给工厂；复杂参数（列表、字典）建议写
自定义工厂函数。官方 CLI agent 默认使用当前 Inspect 任务模型，也可通过
`--agent-arg model=<model>` 指定。

HWE 只有 `hqbd/hwe-agent:pr-1735` 在本地；其余 171 个镜像首次运行时从 GHCR 拉取。
如果某个 HWE 镜像本地已有别名，`build_hwe` 会自动改用 `hqbd/hwe-agent:<tag>`。

## Inspect 映射

- **一个 split 一个 `Task`**。CVDP nonagent 在 Task 级设置 `compose/cvdp.yaml`；
  CVDP agentic、HWE、heavy 把 sandbox 放在 `Sample.sandbox`（heavy 每题一个
  compose，agentic 每题都是同一份 `compose/cvdp.yaml`）。同类型 sample 配置会
  覆盖 task 配置，完全相同的配置在启动前被去重。
- **官方入口**：`hqbd_inspect/official.py` 用 `@task` 暴露五个可运行 split，
  用 `@solver` 暴露 `hqbd_agent`、`hqbd_react_agent`、`hqbd_claude_code_agent`、
  `hqbd_codex_agent`；`run_inspect.py` 只负责从 `configs/hqbd.local.yaml`
  加载凭证并启动官方 `inspect` CLI。
- **每个 sample 一个容器**。Inspect 的 docker provider 为每个 `(sample, epoch)`
  新建一个 compose project，`docker compose up` 后写入 `Sample.files`，执行
  solver，然后在同一个容器里执行 scorer，最后 `compose down`。
- **启动预热**：`startup_sandbox_environments` 会先对所有 sample 的 sandbox 去重并
  执行 `task_init`（本地镜像跳过 pull），所以 `--limit` 只会预热实际选中的 sample。
- **评分时机**：scorer 在 `state.completed = True` 之后、sandbox 仍然存活时运行，
  因此能直接使用 agent 修改后的工作区和镜像里的仿真器。

## 三种执行方式

### agent

`reset_workspace()`（仅 heavy）→ `agent_prompt(mode)` → 官方 agent →
`save_trajectory()`。`hqbd` 使用官方 `react()`，工具是 `bash(timeout=600)`、
`text_editor()` 和 `submit`（`answer_only=True`），`attempts=1` 因此不会在
提交时中途触发 scorer；没有消息数/token/时间上限，完整轨迹写
`runs/<split>/<id>/trajectory.txt`。

没有使用 `basic_agent`，因为它在 task 既没有 `message_limit` 也没有
`token_limit` 时会**默认加 50 条消息上限**，把真实 coding 轨迹截断。
`react()` 不安装任何默认预算，`truncation="disabled"` 也关闭自动截断。

外部 CLI agent（`inspect-swe`）同样由 `agent_prompt(mode="cli")` 写入题面和
环境说明；它们通过官方 `sandbox_agent_bridge` 接管模型调用并记录消息/reasoning/
token。CLI agent 运行结束后由 `save_trajectory()` 导出轨迹。

- CVDP agentic / HWE：题目文件已经在容器里（CVDP 由 `Sample.files` 写入，
  HWE 已在镜像的 `/home/<repo>`）。
- heavy：`/code` 是宿主上的 mutable 工作区，`/opt/hqbd/base` 是只读 base。
  solver 开始前用 base 重置 `/code`，agent 的修改保留在宿主目录里。

### nonagent

`nonagent_solve()`：一次 `generate(tool_calls="none")`，每次调用的输出上限由
`HQBD_MAX_OUTPUT_TOKENS`（默认 64000）控制。这是单次 API 调用的 `max_tokens`，
不是评测预算；CVDP 多文件题加上 reasoning 很容易超过 16K，太小会让 reasoning
吃满配额、正文为空。
prompt 里带 `input.context` 的文件内容；返回内容按

```
### FILE: rtl/foo.sv
```systemverilog
...
```
```

解析，写到 `/code/<relative/path>`。支持多文件（数据集里有 3 道两文件、2 道三文件）。
如果模型返回的是 unified diff，则用 `git apply` / `patch -p1` 应用。解析结果写到
`runs/<split>/<id>/extraction.json`。

### comprehension

`comprehension_solve()`：一次 `generate(tool_calls="none")`，不启动沙箱。
`cid006` / `cid008` 用 BLEU-2（阈值 0.40），`cid009` / `cid010` 用 LLM judge
（`model_roles["judge"]`，阈值 0.7）。指标实现与 CVDP 的 `src/subjective.py` 一致。

## CVDP verifier 的处理

CVDP 原版用 compose 起一个 pytest 服务。HQBD 不启动第二个容器：构建时把
compose 里跑在 OSS 仿真器镜像上的 service 转成 `/tests/cmd_N.sh`，再生成
`/tests/run_services.sh` 和 `/tests/test.sh`。`build: .` 的 service 只有在其
Dockerfile 的 `FROM` 也是 `__OSS_SIM_IMAGE__` 时才保留；`FROM
__VERIF_EDA_IMAGE__` 的题整道排除，否则 verifier 在 OSS 容器里永远无法通过。
评分时：

1. 把 `materials/<split>/<id>/tests/` 打包上传到容器的 `/tests`；
2. 在容器内执行 `bash /tests/test.sh`，日志写 `/tmp/hqbd-verify.log`；
3. 只读 `/logs/verifier/reward.txt`，`reward >= 1` 记 1 分，否则 0 分。

HWE 的 `tests/test.sh` 原样使用：它自己 capture diff、reset 到 base、重放 patch，
再跑 `tb_script.sh` 和 `check_reward.py`。

## 冒烟验证

2026-12-15 在 v0.2.3 环境用 gateway 上的 `deepseek-v4.1-flash` 单连接实跑：

| 入口 / agent | 题目 | 分数 | 观察 |
|---|---|---:|---|
| `run_eval.py --agent hqbd`（官方 `react()`） | `cvdp__hqbd_agentic_64b66b_codec_0001` | 1.0 | 2m50s，151,125 tokens（reasoning 3,773），轨迹/推理/token 导出正常 |
| `run_inspect.py eval ... -T agent=claude-code`（官方 `inspect_swe.claude_code()`） | `cvdp__hqbd_agentic_64b66b_codec_0001` | 1.0 | 1m28s，160,842 tokens（cache read 97,152，reasoning 805） |
| 官方 `inspect eval ...@cvdp_comprehension --model mockllm/model` | 1 条样例 | 0.0 | 仅验证官方 `@task` 加载/执行链路（mock 模型不期望得分） |

v0.2.2 历史冒烟仍保留在 `logs/`、`runs/` 和
[doc/版本迭代说明.md](doc/版本迭代说明.md)：CVDP agentic、HWE、heavy、
nonagentic、comprehension 各 1 条实跑，其中 `heavy_rvx_0004` 为题目自身
题面/testbench 不一致导致的 0 分。其余 `inspect-swe` CLI agent 只完成了构造级
检查，尚未逐个实跑。

不限预算意味着单题可能跑几百步（v0.2.2 HWE 实测 522 条消息）。全量 764 题请按
gateway 的并发配额分批运行；如果出现 `Concurrency limit exceeded`，把
`--max-connections` 降到 1 并避开同一账号下的其他请求。

## 输出

- `logs/*.eval`：Inspect 原始日志（scores、samples、model usage）；
- `runs/<split>/<id>/prompt.txt`、`trajectory.txt`、`reasoning.txt`、
  `token_stats.json`、`completion.txt`、`output/...`、`extraction.json`、
  `model.patch`、`verify.log`、`reward.txt`。

`reasoning.txt` 按 assistant 消息序号单独导出模型 reasoning 内容；
`token_stats.json` 记录按 model 和合计的 input/output/total/cache/reasoning
tokens。通过 `run_eval.py` 运行时两者自动生成；直接使用官方 `inspect` CLI 时，
可用 `export_details.py` 从 `.eval` 导出。

汇总：

```bash
PYTHONPATH=. ... python summarize.py            # logs/ 下全部
PYTHONPATH=. ... python summarize.py logs/xxx.eval
```

`summarize.py` 打印每个 task 的 `mean` / `stderr`、模型 token 用量（含 cache 和
reasoning tokens）以及每个 sample 的分数。
