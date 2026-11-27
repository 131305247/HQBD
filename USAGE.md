# HQBD Agent OSS v0.2.0 使用说明

本包把 HQBD v0.1.0 中的 270 个硬件设计任务（98 CVDP + 172 HWE）转换成
Harbor 任务，可以用同一套命令交给 AI agent 完成并自动判分。

## 1. 环境依赖

| 依赖 | 要求 | 本机验证版本 |
|---|---|---|
| 操作系统 | Linux x86_64 | CentOS 7（glibc 2.17） |
| Docker | daemon 可用，当前用户有权限 | 26.1.4 |
| Python | 3.12（由 uv 管理） | uv 0.13.10 |
| Harbor | 包内 `evaluators/hwe/deps/harbor` | 0.20.0 |
| 磁盘 | CVDP 镜像约 3.4 GB；每个 HWE 仓库镜像约 1.9 GB | |
| 网络 | ghcr.io、registry.npmjs.org、模型 API 端点 | |

不需要 GPU。仿真工具都在镜像里：CVDP 镜像包含 iverilog、verilator、yosys、
cocotb、pytest；HWE 各 PR 镜像自带 RISC-V GCC、Verilator、fusesoc。

安装 Harbor：

```bash
uv tool install --editable ./evaluators/hwe/deps/harbor --force
harbor --version
```

CentOS 7 / glibc 2.17 注意：`tiktoken` 0.12.0 没有兼容 wheel，安装时可加
`--with 'tiktoken==0.11.0'`；`litellm` 使用 1.86.2。

Docker 权限：

```bash
groups | grep docker || echo "当前会话没有 docker 组"
sg docker -c 'docker ps'
```

当前会话没有 docker 组时，所有 harbor / docker 命令用 `sg docker -c '...'`
包一层；或者 `newgrp docker` 后重新登录。

## 2. 文件夹架构

```text
HQBD_agent_oss_v0.2.0/
├── USAGE.md                   # 本文件
├── README.md                  # 项目简介和验证状态
├── configs/hqbd.yaml          # 示例配置（可提交）
├── configs/hqbd.local.yaml    # 本地真实配置（gitignore，不提交）
├── datasets/                  # 270 条统一记录、原始 jsonl、索引、许可证
├── evaluators/                # 原生 CVDP / HWE 评测器快照
├── harness/                   # 任务测试模板、CVDP 镜像 Dockerfile
├── tasks/                     # 生成的 270 个 Harbor 任务
├── tools/                     # 数据集构建、任务生成、校验工具
├── tests/                     # 构建工具单元测试
├── scripts/                   # CVDP 镜像构建脚本
├── docs/                      # 详细设计和运行文档
├── runs/                      # 预留的汇总报告目录
└── jobs/                      # Harbor 运行输出（自动生成）
```

`tasks/` 下每个题目一个目录：

```text
tasks/cvdp__<hqbd_id>/
tasks/hwe__<org>__<repo>__<pr>/
```

`jobs/` 下每次运行一个目录：

```text
jobs/<job-name>/
└── <task>__<random>/
    ├── result.json              # 元数据、token、成本、reward
    ├── verifier/reward.txt      # 1 或 0
    ├── verifier/test-stdout.txt # 完整验证输出
    └── agent/trajectory.json    # 结构化 agent 轨迹
```

## 3. 题目

### 3.1 总览

| 来源 | 数量 | 任务名 | agent 初始拿到什么 | 判分方式 |
|---|---:|---|---|---|
| CVDP v1.1.0 | 98 | `cvdp__<hqbd_id>` | RTL 工程 + 规格文档，目标文件为空 | 隐藏的 cocotb / pytest |
| HWE-bench | 172 | `hwe__<org>__<repo>__<pr>` | 真实仓库的 PR 基线 | 隐藏 `tb_script`，检查全部 fail-to-pass |

CVDP 中有 6 个任务的可选 `xrun` 服务属于商业工具，默认只运行开源服务；
`--strict-oss` 会在构建数据集时去掉这 6 个（264 个）。

### 3.2 CVDP 任务

```text
tasks/cvdp__<hqbd_id>/
├── task.toml
├── instruction.md
├── environment/        # 上传到容器 /code：rtl/、docs/、verif/
└── tests/              # 不下发给 agent
    ├── test.sh
    ├── run_services.sh
    ├── cmd_0.sh ...    # 每个开源服务一条命令
    └── src/            # 原生 CVDP harness
```

验证流程：`run_services.sh` 解析 harness 的 `.env`（`KEY = value` 格式），
逐个执行 `cmd_N.sh`，全部成功才写 reward 1。所有任务共用镜像
`hqbd/cvdp-agent:v1`，执行前需要先构建。

CVDP agentic 记录没有标准解（`patch` 字段只有文件名），因此只能跑 `nop`
基线验证 0 分，不能跑 oracle。

### 3.3 HWE 任务

```text
tasks/hwe__<org>__<repo>__<pr>/
├── task.toml
├── instruction.md
├── environment/.keep
├── tests/
│   ├── test.sh
│   ├── tb_script.sh
│   ├── expected_tests.json
│   └── check_reward.py
└── solution/solve.sh          # 标准修复，仅 oracle 使用
```

每个任务引用自己的镜像
`ghcr.io/pku-liang/<org>_m_<repo>:pr-<N>`。验证流程：`test.sh` 把仓库重置到
镜像内记录的基线，重新应用 agent 的 diff，执行 `tb_script.sh`，解析
`TEST: <name> ... PASS`，所有预期测试都 PASS 才写 reward 1。

`prepare_script.sh` 只在镜像构建时执行过一次，验证时不会重跑。

### 3.4 已验证状态（2026-11-27）

- CVDP：98/98 `nop` 基线，0 异常、全部 reward 0；`claude-code` 跑
  `cvdp__hqbd_agentic_64b66b_codec_0001` 得 reward 1（16/16 测试，约 4.5 分钟）。
- HWE：`oracle` 跑 `hwe__lowrisc__ibex__1735` 得 reward 1
  （`pmp_ifetch_flush ... PASS`，34 秒）；HWE 的真实 agent 路径尚未实测。
- 本地已缓存 35 个 ibex 任务的镜像；其余仓库需要先拉取。

## 4. 配置说明

`configs/hqbd.yaml` 是可提交的示例。先复制成本地配置，再填入真实值：

```bash
cp configs/hqbd.yaml configs/hqbd.local.yaml
$EDITOR configs/hqbd.local.yaml
```

`configs/*.local.yaml` 已在 `.gitignore` 中，不会进入 git。

| 字段 | 说明 |
|---|---|
| `job_name` / `jobs_dir` | 输出到 `jobs/<job_name>/` |
| `n_attempts` | 每个任务的重复次数 |
| `timeout_multiplier` | 对 `task.toml` 超时的整体倍数 |
| `orchestrator.n_concurrent_trials` | 并发任务数（每个任务 4 CPU / 16 GB） |
| `environment.delete` | 跑完是否删除容器；设为 `false` 可进容器查看 agent 产物 |
| `environment.env` | 容器级环境变量（相当于 `docker run -e`），所有进程（含 verifier）可见；本包不需要，保持为空 |
| `agents[]` | agent 名称、模型、`kwargs`；`env` 只注入 agent 进程，凭据放这里 |
| `datasets[]` | 任务目录、任务名通配符、`n_tasks` 上限 |

任务选择：

- `task_names` 支持通配符，例如 `"cvdp__*"`、`"hwe__lowrisc__ibex__*"`；
- `n_tasks` 对每个 `datasets` 条目独立生效，去掉即跑全量；
- 只跑一个任务时，直接写任务目录名；
- `-i` / `-l` 不能和 `-c` 同时使用：要么改 YAML，要么去掉 `-c` 用命令行选。

凭据：

- 在 `configs/hqbd.local.yaml` 里配置：`ANTHROPIC_BASE_URL`（网关地址）、
  `ANTHROPIC_AUTH_TOKEN`（key）、`agents[].model_name`（模型名）；
- token 写明文或 `${ANTHROPIC_AUTH_TOKEN}` 都可以。明文方式不需要 export
  （已实测）；明文只放在 `.local.yaml`，示例文件里不要填真实值；
- 模型名只在 `agents[].model_name` 写一次，adapter 会据此设置
  `ANTHROPIC_MODEL`，`env` 里不需要再重复模型名或 alias 变量
  （实测 56 次请求全部命中该模型）；
- 凭据只放 `agents[].env`：它只作用于 agent 进程；`environment.env` 是容器级
  变量，启动时写进容器环境，验证脚本和测试也能读到，因此示例配置留空。
  只有 task/verifier 自身需要的变量才放进 `environment.env`；
- 官方 Anthropic API 用 `ANTHROPIC_API_KEY`；兼容网关用 `ANTHROPIC_AUTH_TOKEN`；
- 不要把空的 `ANTHROPIC_API_KEY` 同时放进 agent env，否则会覆盖 token。

切换 agent：

```bash
harbor run -c configs/hqbd.local.yaml -a nop -m nop        # 0 分基线
harbor run -c configs/hqbd.local.yaml -a oracle -m oracle  # 标准解
harbor run -c configs/hqbd.local.yaml -m <model-id>        # 只换模型
```

OpenAI 兼容接口改用 LiteLLM 驱动的 `mini-swe-agent`：

```yaml
agents:
  - name: mini-swe-agent
    model_name: openai/<model-id>        # 必须是 provider/model 格式
    env:
      OPENAI_BASE_URL: ${OPENAI_BASE_URL:-}
      OPENAI_API_KEY: ${OPENAI_API_KEY:-}
```

原生厂商按 LiteLLM 前缀命名并设置对应 key：`deepseek/...` 配
`DEEPSEEK_API_KEY`，`openrouter/...` 配 `OPENROUTER_API_KEY` 等。

超时在 `task.toml` 的 `[agent].timeout_sec` 和 `[verifier].timeout_sec`，
再乘以配置里的 `timeout_multiplier`。

## 5. 使用命令

首次准备：

```bash
uv tool install --editable ./evaluators/hwe/deps/harbor --force
sg docker -c 'bash scripts/build_cvdp_image.sh'
sg docker -c 'bash evaluators/hwe/scripts/pull_images.sh ibex \
  --dataset datasets/hqbd_agent_oss_v0.2.0/hwe_published.jsonl'
```

脚本没有可执行位，统一用 `bash` 调用。

模型凭据：

先创建本地配置并填入真实值（`configs/hqbd.local.yaml` 不会提交）：

```bash
cp configs/hqbd.yaml configs/hqbd.local.yaml
# 编辑：ANTHROPIC_BASE_URL、ANTHROPIC_AUTH_TOKEN、model_name
```

如果 token 保持 `${ANTHROPIC_AUTH_TOKEN}`，则先 export：

```bash
export ANTHROPIC_BASE_URL=https://your-gateway.example.com
export ANTHROPIC_AUTH_TOKEN=...
```

跑默认的 CVDP 试点（5 个任务，`claude-code`）：

```bash
sg docker -c 'harbor run -c configs/hqbd.local.yaml'
```

跑基线和标准解：

```bash
sg docker -c 'harbor run -c configs/hqbd.local.yaml -a nop -m nop'
sg docker -c 'harbor run -c configs/hqbd.local.yaml -a oracle -m oracle'
```

跑 HWE：先取消 `configs/hqbd.local.yaml` 里 HWE 条目的注释，并确保镜像已拉取：

```bash
sg docker -c 'harbor run -c configs/hqbd.local.yaml'
```

不经过配置文件、直接用命令行选任务：

```bash
sg docker -c 'harbor run --path tasks -i "cvdp__*" -l 10 \
  -a claude-code -m '<model-id>' \
  --ae "ANTHROPIC_BASE_URL=${ANTHROPIC_BASE_URL}" \
  --ae "ANTHROPIC_AUTH_TOKEN=${ANTHROPIC_AUTH_TOKEN}"'
```

查看结果：

```bash
harbor view jobs/<job-name>

jq '.stats' jobs/<job-name>/result.json
T=$(ls -d jobs/<job-name>/*/ | head -1)
cat "$T/verifier/reward.txt"
tail -20 "$T/verifier/test-stdout.txt"
jq -r '.steps[] | "\(.step_id)\t\(.source)\t\([.tool_calls[]?.function_name] | join(","))\t\(.message[0:80])"' \
  "$T/agent/trajectory.json"
```

校验任务与数据集：

```bash
uv run --no-project python tools/validate_dataset.py
uv run --no-project python tools/validate_tasks.py
uv run --no-project --with pyyaml python -m unittest discover -s tests -t .
```

## 6. 维护工具

| 工具 | 作用 |
|---|---|
| `tools/build_dataset.py` | 从 HQBD v0.1.0 生成 270 条记录；`--check` 只比对不写盘 |
| `tools/build_tasks.py` | 生成 Harbor 任务；`--source cvdp/hwe/both`、`--force`、`--limit`、`--ids` |
| `tools/validate_dataset.py` | 校验数量、ID、指针和哈希 |
| `tools/validate_tasks.py` | 校验任务 layout、reward 链路、评测材料泄漏、CVDP env 解析、HWE prepare 流程 |
| `tests/` | 构建工具的单元测试 |
| `scripts/build_cvdp_image.sh` | 构建 `hqbd/cvdp-agent:v1` |
| `evaluators/hwe/scripts/pull_images.sh` | 拉取 HWE per-PR 镜像，并额外打 `hwebench/` 本地标签 |
| `FIXES-v0.2.0.patch` | 相对原始 zip 的修复补丁，用 `git apply` 应用 |

修改任务生成逻辑后的重建顺序：

```bash
uv run --no-project python tools/build_dataset.py --check
uv run --no-project python tools/build_dataset.py
uv run --no-project python tools/validate_dataset.py
uv run --no-project --with pyyaml python tools/build_tasks.py --source both --force
uv run --no-project python tools/validate_tasks.py
uv run --no-project --with pyyaml python -m unittest discover -s tests -t .
```

改完生成逻辑后，建议至少重跑一个 `nop` 试点确认验证器链路。
