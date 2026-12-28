# HQBD 配置目录

本目录中所有用户可配置项按“一个条目一个文件”组织：

```text
config/
├── hqbd.yaml              # 数据集/运行时/评分配置 + 默认 agent 与 api_profile
├── hqbd.example.yaml      # 本地 API profile 模板
├── hqbd.local.yaml        # 本地凭证（gitignored，唯一允许保存 token 的文件）
├── agents/<name>.yaml     # 一个 agent 一个文件
├── mcp/<name>.yaml        # 一个 MCP server 一个文件
└── skills/<name>.yaml     # 一个 skill 一个文件
```

文件名（去掉 `.yaml`/`.yml`）就是条目名。以 `_` 或 `.` 开头的文件（例如
`_example.yaml`）是示例/草稿，加载时会跳过。也可以直接增删文件；`qbd`
提供了对应的管理命令：

```bash
./qbd agents
./qbd add-agent my-agent --builtin hqbd --mcp my-mcp --skill my-skill
./qbd remove-agent my-agent --yes

./qbd mcp
./qbd add-mcp my-mcp --type stdio --command npx --arg -y \
  --arg @modelcontextprotocol/server-filesystem --arg /workspace
./qbd remove-mcp my-mcp --yes

./qbd skills
./qbd add-skill my-skill --description "..." --instructions "..."
./qbd add-skill my-skill --path skills/my-skill   # 含 SKILL.md 的目录
./qbd remove-skill my-skill --yes
```

## Agent：`config/agents/<name>.yaml`

```yaml
type: builtin          # builtin | custom
builtin: hqbd          # type: builtin 时必填
# factory: ./my_agent.py@create_solver   # type: custom 时必填，
#                                        # module.path:factory 或 file.py@factory
description: 说明（可选）
args:                  # 传给工厂的参数（可选；CLI --agent-arg 会覆盖）
  attempts: 1
mcp: [my-mcp]          # 引用 config/mcp/<name>.yaml（可选）
skills: [my-skill]     # 引用 config/skills/<name>.yaml（可选）
```

`type: custom` 的工厂返回 Inspect `Solver`、`Agent` 或它们的列表。若配置了
`mcp`/`skills`：

- `type: custom` 的工厂必须接受 `mcp_servers=`（Inspect `MCPServerConfig`
  列表）和/或 `skills=`（路径或 Inspect `Skill` 列表）参数，否则会在构造时报错。
- 内置 agent 的支持情况：

| 内置 agent | MCP | Skill |
|---|---|---|
| `hqbd` | ✅（注入 React tools） | ✅（注入 `skill()` tool） |
| `claude-code`、`codex`、`gemini-cli`、`deepseek-harness`、`kimi-code`、`opencode` | ✅ | ✅ |
| `antigravity` | ✅ | — |
| `pi` | — | ✅ |
| `mini-swe-agent` | — | — |

## MCP server：`config/mcp/<name>.yaml`

stdio 类型：

```yaml
type: stdio
description: 说明（可选）
command: npx
args: ["-y", "@modelcontextprotocol/server-filesystem", "/workspace"]
cwd: /workspace        # 可选
env:
  EXAMPLE_TOKEN: "${MCP_TOKEN}"
tools: all             # 或工具名/glob 列表；默认 all
```

http / sse 类型：

```yaml
type: http             # http 或 sse
url: "<mcp-server-url>"
headers:
  Authorization: "Bearer ${MCP_TOKEN}"
tools: all
```

`env`/`headers`/`url` 中的 `${VAR}` 会在实际构造 MCP 配置时从环境变量展开
（包括 runner 从 `config/hqbd.local.yaml` 导出的 profile 环境变量）；引用的变量
未设置会报错。不要把真实 token 直接写进受版本管理的普通配置文件，凭证只放在
`config/hqbd.local.yaml` 或环境变量中。

## Skill：`config/skills/<name>.yaml`

两种写法二选一。

目录形式（目录内需有 `SKILL.md`，目录名需与 skill name 一致）：

```yaml
path: skills/my-skill
description: 可选说明（不填则使用 SKILL.md 中的 description）
```

内联形式：

```yaml
description: 说明
instructions: |
  详细指令……
license: 可选
compatibility: 可选
allowed_tools: 可选
```

`path` 相对路径从 HQBD 仓库根目录解析；也可写绝对路径。内联形式还支持
`scripts`、`references`、`assets`、`metadata` 字段（同 Inspect `Skill`）。
