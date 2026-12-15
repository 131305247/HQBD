# HQBD v0.2.2 — CVDP + HWE on Inspect AI

把 CVDP v1.1.0 和 HWE-bench 两套数据统一成 Inspect AI 的 `Task` / `Sample`，
每个 sample 一个独立容器，评分在容器销毁前完成。**没有加任何 `message_limit`、
`token_limit`、`time_limit` 或 `working_limit`**。

## 包含的题目

两套原始数据集共 **1289 道，全部登记、分类并写入 `data/`**。其中 **773 道**
可以在本包的 OSS 工具链上运行；其余 **516 道**保留题面、可获得的初始文件和
原生 harness，但需要 licensed EDA 或 VCS，默认 runner 不会执行。OpenTitan
没有发布镜像，因此只保留题面和测试 harness，仓库需另行准备。

### 可运行（773）

| split | 数量 | 任务类型 | 执行方式 | sandbox |
|---|---:|---|---|---|
| `cvdp_agentic` | 99 | agentic code generation | agent（bash + text_editor） | Sample 级，统一个 `compose/cvdp.yaml`（Inspect 去重） |
| `hwe` | 172 | issue resolution | agent | Sample 级，每题一个 `ghcr.io/pku-liang/...` 镜像 |
| `cvdp_nonagentic` | 302 | non-agentic code generation | 单次模型调用，无工具 | Task 级，统一 `hqbd/cvdp-agent:v1` |
| `cvdp_comprehension` | 123 | code comprehension | 单次模型调用，无工具 | 无 sandbox |
| `cvdp_heavy` | 77 | heavy agentic code generation | agent | Sample 级，每题一个 compose（base 只读 + `/code` 可写） |
| **合计** | **773** | | | |

### 已登记、当前不可运行（516）

| split | 数量 | 任务类型 | 所需工具链 | 保留内容 |
|---|---:|---|---|---|
| `cvdp_agentic_eda` | 61 | agentic code generation | Cadence Xcelium + IMC | `instruction.md`、`environment/`、`tests/native/` |
| `cvdp_nonagentic_eda` | 187 | non-agentic code generation | Cadence Xcelium + IMC | 同上 |
| `cvdp_heavy_eda` | 23 | heavy agentic code generation | Cadence Xcelium + IMC | `instruction.md`、`tests/native/`、`workspaces/heavy_base_eda/` |
| `hwe_opentitan` | 245 | issue resolution | Synopsys VCS | `instruction.md`、`tests/`（`test.sh`、`tb_script.sh`、检查器） |
| **合计** | **516** | | | |

每条 JSONL 记录都带统一分类字段：`task_type`、`execution`、`toolchain`
（`oss` / `licensed_eda` / `vcs` / `none`）、`runnable`、`commercial`、
`difficulty`、`category_id` 和 `requirements`。`data/manifest.json` 另有
`classification` 汇总和逐 split 说明。运行 `run_eval.py --list-splits` 可打印
全部 9 个 split 的数量、类型和可运行标记。

## 目录

```
v0.2.2/
  hqbd_inspect/
    paths.py       路径常量
    build.py       从 v0.2.0 任务目录 + 原版 JSONL 生成 data/*.jsonl 和 materials/
    harness.py     把 CVDP 的 compose verifier 转成容器内 shell 脚本
    tasks.py       Task / Sample 定义
    solvers.py     agent / nonagent / comprehension 三种 solver
    scorers.py     harness 评分 + BLEU/LLM judge 评分
    metrics.py     与 CVDP subjective.py 一致的 BLEU-2 / ROUGE-2
    runner.py      gateway 配置 + Inspect eval()
  build_dataset.py 生成数据（一次性）
  run_eval.py      运行评测
  summarize.py     汇总 .eval 日志
  package_release.sh 生成干净的可迁移发布目录
  data/            9 个 split 的 JSONL + manifest.json
  materials/       每题的 environment/ 和隐藏 tests/（含 516 道非运行题的原生 harness）
  compose/         cvdp.yaml、hwe/*.yaml、heavy/*.yaml（均为相对路径）
  workspaces/      heavy 的 base/mutable，以及 heavy_base_eda/（23 道 EDA heavy 初始树）
  configs/         hqbd.example.yaml（复制为 hqbd.local.yaml 后填 token）
  docker/          hqbd/cvdp-agent:v1 的 Dockerfile 和构建脚本
  logs/            Inspect .eval 日志
  runs/            每题的 prompt、completion、patch、verifier log
  doc/             使用说明、版本迭代说明、独立发布说明
```

详细文档：

- [doc/使用说明.md](doc/使用说明.md)：题目构成、目录、环境、运行、评分和输出；
- [doc/版本迭代说明.md](doc/版本迭代说明.md)：v0.2.0 → v0.2.1 → v0.2.2 的演进、
  修复记录和已知限制；
- [doc/独立发布说明.md](doc/独立发布说明.md)：相对路径、发布包内容、镜像构建和
  迁移检查清单；
- [doc/Harbor与Inspect对比.md](doc/Harbor与Inspect对比.md)：两套框架的定位、
  抽象、能力边界，以及 Inspect 能否取代 Harbor。

## 构建

```bash
cd .../v0.2.2
PYTHONPATH=. /path/to/v0.2.1/.venv/bin/python build_dataset.py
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
  以及 `workspaces/heavy_base_eda/<id>/`（23 道 EDA heavy 的初始树）。

## 运行

本机 Docker 只对 `docker` 组开放，所有命令都要走 `sg docker`：

```bash
sg docker -c 'cd .../v0.2.2 && PYTHONPATH=. /path/to/v0.2.1/.venv/bin/python \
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
`HQBD_agent_oss_v0.2.0/configs/hqbd.local.yaml`）：`agents[0].model_name`、
`ANTHROPIC_BASE_URL`、`ANTHROPIC_AUTH_TOKEN`。首次使用先
`cp configs/hqbd.example.yaml configs/hqbd.local.yaml` 并填入凭证。runner 把
token 注入 `ANTHROPIC_API_KEY` / `ANTHROPIC_AUTH_TOKEN`，不打印、不写日志。
`--config` 可以换配置文件。

HWE 只有 `hqbd/hwe-agent:pr-1735` 在本地；其余 171 个镜像首次运行时从 GHCR 拉取。
如果某个 HWE 镜像本地已有别名，`build_hwe` 会自动改用 `hqbd/hwe-agent:<tag>`。

## Inspect 映射

- **一个 split 一个 `Task`**。CVDP nonagent 在 Task 级设置 `compose/cvdp.yaml`；
  CVDP agentic、HWE、heavy 把 sandbox 放在 `Sample.sandbox`（heavy 每题一个
  compose，agentic 每题都是同一份 `compose/cvdp.yaml`）。同类型 sample 配置会
  覆盖 task 配置，完全相同的配置在启动前被去重。
- **每个 sample 一个容器**。Inspect 的 docker provider 为每个 `(sample, epoch)`
  新建一个 compose project，`docker compose up` 后写入 `Sample.files`，执行
  solver，然后在同一个容器里执行 scorer，最后 `compose down`。
- **启动预热**：`startup_sandbox_environments` 会先对所有 sample 的 sandbox 去重并
  执行 `task_init`（本地镜像跳过 pull），所以 `--limit` 只会预热实际选中的 sample。
- **评分时机**：scorer 在 `state.completed = True` 之后、sandbox 仍然存活时运行，
  因此能直接使用 agent 修改后的工作区和镜像里的仿真器。

## 三种执行方式

### agent

`reset_workspace()`（仅 heavy）→ `agent_prompt()` → `agent_loop()`。循环用
`bash(timeout=600)`、`text_editor()` 和 `submit`，agent 调用 `submit` 即结束；
没有消息数/token/时间上限，完整轨迹写 `runs/<split>/<id>/trajectory.txt`。

注意：没有直接使用 `inspect_ai.solver.basic_agent`，因为它在 task 既没有
`message_limit` 也没有 `token_limit` 时会**默认加 50 条消息上限**，把真实
coding 轨迹截断。`agent_loop()` 是等价实现，但所有预算都不设置；它也**不会**
在 `submit` 时中途调用 scorer（那会在同一容器里跑 verifier、改坏工作区）。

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

CVDP 原版用 compose 起一个 pytest 服务。v0.2.2 不启动第二个容器：构建时把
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

2026-12-13/14 用 gateway 上的 `deepseek-v4.1-flash` 实跑（单连接）：

| split | 题目 | 分数 | 观察 |
|---|---|---:|---|
| `cvdp_agentic` | `cvdp__hqbd_agentic_64b66b_codec_0001` | 1.0 | 16/16 pytest PASS，489K tokens |
| `cvdp_agentic` | `cvdp__hqbd_agentic_binary_search_tree_algorithms_0009`（新补 commercial） | 1.0 | 519 条消息，34m39s，4 组 cocotb 参数全 PASS，19.1M tokens |
| `hwe` | `hwe__lowrisc__ibex__1735` | 1.0 | 522 条消息，1h25m，28.9M tokens（24.1M 为 cache read） |
| `cvdp_heavy` | `cvdp_heavy__cvdp_agentic_heavy_rvx_0004` | 0.0 | 挂载、base 重置、iverilog+cocotb 全链路正常；题面写 `clk/rst`，隐藏 testbench 用 `clock/reset/halt`，属题目自身不一致 |
| `cvdp_nonagentic` | `cvdp_nonagentic__cvdp_copilot_huffman_0001` | 1.0 | 两个文件都写出；output 30.5K tokens（reasoning 25.9K），16K 上限会截断 |
| `cvdp_comprehension` | `cvdp_comprehension__cvdp_copilot_64b66b_encoder_0004`（cid009） | 1.0 | LLM judge 返回 `{"score": 1.0}` |

不限预算意味着单题可能跑几百步（HWE 实测 522 条消息）。全量 773 题请按
gateway 的并发配额分批运行；如果出现 `Concurrency limit exceeded`，把
`--max-connections` 降到 1 并避开同一账号下的其他请求。

## 输出

- `logs/*.eval`：Inspect 原始日志（scores、samples、model usage）；
- `runs/<split>/<id>/prompt.txt`、`trajectory.txt`、`reasoning.txt`、
  `token_stats.json`、`completion.txt`、`output/...`、`extraction.json`、
  `model.patch`、`verify.log`、`reward.txt`。

`reasoning.txt` 按 assistant 消息序号单独导出模型 reasoning 内容；
`token_stats.json` 记录按 model 和合计的 input/output/total/cache/reasoning
tokens。两者在每次 eval 后自动生成，也可用 `export_details.py` 从 `.eval`
重新导出。

汇总：

```bash
PYTHONPATH=. ... python summarize.py            # logs/ 下全部
PYTHONPATH=. ... python summarize.py logs/xxx.eval
```

`summarize.py` 打印每个 task 的 `mean` / `stderr`、模型 token 用量（含 cache 和
reasoning tokens）以及每个 sample 的分数。
