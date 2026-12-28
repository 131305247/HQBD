# Harbor 与 Inspect 框架对比

本文只做简要对比，帮助判断 HQBD 为什么选 Inspect，以及 Inspect 能否取代
Harbor。对比对象是本项目实际用过的 Harbor 0.20.0、Inspect AI 0.3.297 与
官方配套的 `inspect-swe` 0.3.5。

## 1. 一句话定位

- **Harbor**：面向 **agent** 的沙箱评测/编排框架。一个 Job 下跑多个 Trial，
  每个 Trial 用一个 agent adapter 在任务环境里执行，最后由 verifier 判分。
- **Inspect**：通用的 **LLM 评测**框架。一个 `Task` 包含多个 `Sample`，每个
  Sample 交给 `Solver` 执行，再由 `Scorer` 评分；Solver 可以是单次模型调用，
  也可以是带工具的 agent 循环。

**能否取代**：对 HQBD 这类“模型 + 隐藏 harness”的评测，Inspect 可以取代
Harbor；对 Harbor 的现成 agent 矩阵、云沙箱和多阶段任务生态，Inspect 不能完全
取代。

## 2. 核心抽象对照

| 维度 | Harbor 0.20.0 | Inspect AI 0.3.297 + inspect-swe 0.3.5 |
|---|---|---|
| 核心模型 | Job → Trial → Agent / Verifier | `eval()` → `Task` → `Sample` → `Solver` / `Scorer` |
| 任务定义 | 目录 + `task.toml` + `instruction.md` + `environment/` + `tests/` | Python `Task` + `Dataset`/`Sample`，sandbox 用 `SandboxEnvironmentSpec` |
| 执行单元 | 一个 Trial 对应一次 agent rollout | 一个 Sample 对应一次 solver 执行（可带 sandbox） |
| 非 agent 题 | 没有原生“单次 generate”类型；`nop`/`oracle` 是不调模型的伪 agent，其他题需要套 agent 或写 adapter | 原生支持：`generate(tool_calls="none")`，可以完全不起 sandbox |
| Agent 接入 | 自带数十个 agent adapter（claude-code、codex、cursor-cli、gemini-cli、openhands 等） | 原生 `react()` 可搭工具循环；官方 `inspect-swe` 提供 `claude_code`、`codex_cli`、`gemini_cli`、`deepseek_harness`、`kimi_code`、`opencode`、`mini_swe_agent`、`pi`、`antigravity` 等 CLI agent，经 `sandbox_agent_bridge` 接管模型调用 |
| 工具 / MCP | 任务可声明 `mcp_servers`，agent 侧也有工具生态 | 原生 `mcp_tools`、`mcp_server_stdio/http/sandbox`，工具即 Python callable |
| Skill | 有 `skills/` 和 `AgentSkillLock` 等一等公民支持 | 没有原生 Skill 抽象；只能用 prompt/context 或自定义工具模拟 |
| 沙箱 | Docker 之外还有 Modal、E2B、Daytona、EC2、GKE、Runloop 等大量后端 | 仍以 Docker 和 local 为主；云沙箱需外部扩展 |
| 评分 | verifier 在容器内执行并写 `reward.txt`；支持 separate verifier、collect hook、多阶段 verifier | Python `Scorer` 在容器存活时执行；可跑命令、读文件，也可调模型做 judge |
| 多阶段任务 | `[[steps]]` 原生支持，每步可有自己的 agent/verifier 和独立环境 | 没有同等的多阶段任务 schema；需要多个 Task/Solver 自己组合 |
| 结果 | `jobs/<job>/<trial>/result.json`、`verifier/`、`agent/trajectory.json` | `.eval` 结构化日志（scores、samples、usage），另有自定义 `runs/` 产物 |
| 查看方式 | `harbor view <job>` | `inspect view` / Python 读 `EvalLog` |
| 扩展方式 | 任务目录、adapter、agent、sandbox provider、registry | Python API：Task/Sample/Solver/Scorer/Tool/Sandbox 均可编程扩展 |

## 3. 关键差异

### 3.1 Harbor 以 agent 为中心，Inspect 以评测为中心

Harbor 的 Trial 天然假设“有一个 agent 在环境里多轮操作”。即使 `nop` 和
`oracle` 也只是不调用模型的特殊 agent，不能用一次普通模型调用直接产出文件。
Inspect 的 `Solver` 没有这个假设：单次生成、无工具、无 sandbox 都是合法形态。

对 HQBD 的 nonagentic 和 comprehension 题，这一点很关键：在 Inspect 里就是一次
`generate()`；在 Harbor 里要么包一个伪 agent，要么改 adapter，评分语义也会被
agent 循环干扰。

### 3.2 Harbor 的 agent / 沙箱生态更宽

Harbor 自带几十种现成 coding agent adapter，以及 Modal、E2B、Daytona、EC2、
GKE 等云沙箱。如果目标是“把市面上各种 agent 产品放在同一套题上横向对比”，
Harbor 的接入成本明显更低。

Inspect 的优势是可控：agent 循环、工具集合、停止条件、评分逻辑都在 Python
代码里，适合做受控实验和自定义 benchmark。v0.2.3 起通过官方 `inspect-swe`
已经覆盖主流 CLI coding agent，不必再为每个 CLI 自写 bridge；非 `inspect-swe`
覆盖的自研 agent 仍可通过自定义 `@solver`/`@agent` 或 import path 接入。

### 3.3 任务格式不同

Harbor 是“一个任务一个目录 + TOML”，偏声明式，适合把任务当数据分发；Inspect
是“Python 里构造 Task/Dataset”，偏编程式，适合从 JSONL、数据库或任意函数动态
生成 sample。

HQBD（v0.2.2 起）把 Harbor 风格的任务目录转换成 JSONL/题目包，再用
Inspect 的 `Task`/`Sample` 驱动。运行时不再需要 Harbor。v0.2.3 进一步改为
`tasks/<split>/<id>/` 自包含题目包 + `config/hqbd.yaml` 统一配置，并改用
官方 `inspect eval` 入口与官方 agent 组件，仍不依赖 `inspect-harbor`。

### 3.4 评分位置和隔离方式不同

Harbor 支持 verifier 与 agent 共用环境，也支持 separate verifier 和独立
collect hook；Inspect 的 scorer 默认在同一个 sample sandbox 里、teardown 之前
执行。对“隐藏测试不能被 agent 看到”的需求，两者都能做到（测试在 agent 结束后
才上传/执行），但 Harbor 的 separate verifier 在多阶段和 sidecar 场景更灵活。

### 3.5 多阶段与 Skill

Harbor 原生支持多阶段任务、每阶段独立 verifier 环境和 skill 锁；Inspect 没有
对应的第一等抽象。HQBD 的题都是单阶段（agent 结束后跑一次隐藏 harness），所以
没有用到这些能力，也不构成损失。

## 4. Inspect 能否取代 Harbor

### 4.1 对 HQBD：可以，而且已经取代

v0.2.3 已经不依赖 Harbor：

- 1289 道题按 agent/nonagent 与 commercial/nocommercial 两个维度分为四类；
  764 道可在开源工具链运行，525 道以 `runnable: false` 登记并保留原生
  harness（商业 EDA 280、VCS 245）；
- 需要商业 EDA 的题在 `verifier` 中保留原始 harness 描述；开源题直接使用材料中的
  `test.sh`；
- 评分仍在容器销毁前完成，隐藏测试仍然只在 agent 结束后上传；
- 没有 `message_limit`/`token_limit`/`time_limit`/`working_limit`；
- 运行结果、token 用量、每题产物由 `.eval` + `runs/` 保存；
- agent 层使用官方 `react()` 和 `inspect-swe`（`inspect-ai==0.3.297`、
  `inspect-swe==0.3.5`），并通过 `hqbd_inspect/official.py` 暴露标准
  `inspect eval` 入口。

对本项目的“统一跑全部 HQBD 题、保留原生 harness、支持非 agent 题”这个目标，
Inspect 已经覆盖 Harbor 的那部分能力。

### 4.2 不能完全取代的场景

如果目标是下面这些，Harbor 仍然更合适：

1. **横向评测大量现成 agent 产品**：Harbor 的 adapter 列表和安装/认证逻辑已经
   写好；Inspect 通过 `inspect-swe` 已覆盖多数主流 CLI coding agent，但列表和
   版本管理仍不如 Harbor 广；
2. **需要云沙箱**：Harbor 有 Modal/E2B/Daytona/EC2/GKE 等后端，Inspect
   主要仍是 Docker/local；
3. **多阶段任务、separate verifier、sidecar 评分**：Harbor 的任务 schema 原生
   支持，Inspect 要自己组合；
4. **依赖 Harbor skill/registry/lock 的工作流**：Inspect 没有等价物。
