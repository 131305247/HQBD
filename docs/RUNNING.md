# Running

## Prerequisites

- Docker daemon
- Harbor CLI matching `evaluators/hwe/deps/harbor`
- Agent credentials in `configs/hqbd.local.yaml` or the host environment

Install Harbor from the bundled snapshot:

```bash
uv tool install --editable ./evaluators/hwe/deps/harbor --force
harbor --version
```

## Agent credentials

`configs/hqbd.yaml` is a committable example. Copy it to the gitignored
`configs/hqbd.local.yaml` and fill in the gateway:

```bash
cp configs/hqbd.yaml configs/hqbd.local.yaml
```

```yaml
agents:
  - name: claude-code
    model_name: <model-id>
    env:
      ANTHROPIC_BASE_URL: https://your-gateway.example.com
      ANTHROPIC_AUTH_TOKEN: ${ANTHROPIC_AUTH_TOKEN}
```

The adapter derives `ANTHROPIC_MODEL` from `model_name`, so the model is
configured once; do not repeat it in `env`. The adapter also merges
`agents[].env` after resolving credentials, so writing the URL here is enough:
no host export is needed. Verified with both variables unset in the shell
(`env -u ANTHROPIC_BASE_URL -u ANTHROPIC_AUTH_TOKEN`): reward 1 on
`cvdp__hqbd_agentic_64b66b_codec_0001` in 2m39s. A run with `environment.env`
empty and only the URL and token in `agents[].env` also scored reward 1
(8m18s), with all 56 model requests hitting the configured model.

Credentials belong in `agents[].env` only. `environment.env` is applied to the
container at startup (like `docker run -e`), so every process in the container,
including the verifier and test scripts, can read it. The agent adapter needs
the credentials only in the agent process, so the config leaves
`environment.env` empty; use it only for variables the tests or services
themselves need.

A literal key may be written in `configs/hqbd.local.yaml`; never put one in
`configs/hqbd.yaml`, which is meant for git. `configs/*.local.yaml` is already
gitignored. If a key was committed by mistake, run
`git rm --cached configs/hqbd.local.yaml` and rotate it. For the official
Anthropic API, set `ANTHROPIC_API_KEY` instead and drop the
`ANTHROPIC_AUTH_TOKEN` line: the adapter copies whichever one is present into
`ANTHROPIC_API_KEY`, and a later empty value would overwrite it.

For a one-off run without the config file, `--ae` requires `KEY=VALUE` (a bare
`ANTHROPIC_API_KEY` is rejected):

```bash
harbor run --path tasks -i 'cvdp__*' -l 10 \
  -a claude-code -m '<model-id>' \
  --ae 'ANTHROPIC_BASE_URL=${ANTHROPIC_BASE_URL}' \
  --ae 'ANTHROPIC_AUTH_TOKEN=${ANTHROPIC_AUTH_TOKEN}'
```

For a non-Anthropic provider, switch `agents[].name` to `mini-swe-agent`
(LiteLLM), use a `provider/model` name, and forward `OPENAI_BASE_URL` /
`OPENAI_API_KEY`; the `agents[].env` block above shows the exact shape. Native providers use their LiteLLM prefix and key variable
(`deepseek/...` with `DEEPSEEK_API_KEY`, `openrouter/...` with
`OPENROUTER_API_KEY`, ...). The `nop` and `oracle` agents need no credentials.

## CVDP shared image

All 98 CVDP tasks use `hqbd/cvdp-agent:v1`:

```bash
./scripts/build_cvdp_image.sh
```

The image is `nvidia/cvdp-sim:v1.0.0` plus Node/npm/curl/git for Harbor's
installed agents. It also ships `claude-code` (pinned by
`CLAUDE_CODE_VERSION`, default 2.1.330): Harbor skips its runtime install when
`claude` is already on `PATH`, which matters where `downloads.claude.ai` is
blocked but the npm registry is reachable. Build with
`--build-arg INSTALL_CLAUDE_CODE=0` to leave the image agent-free.

## HWE per-PR images

Each HWE task references its own `ghcr.io/pku-liang/...:pr-N` image. Pull the
repositories you plan to run:

```bash
./evaluators/hwe/scripts/pull_images.sh ibex \
  --dataset datasets/hqbd_agent_oss_v0.2.0/hwe_published.jsonl
```

The script tags images locally as `hwebench/...:pr-N`. The task.toml files use
the registry name, so either pull the registry image directly or retag it.

## Smoke test

CVDP agentic records have no golden solution, so the oracle smoke uses HWE
tasks. Uncomment the HWE entry under `datasets` in `configs/hqbd.local.yaml` first:

```bash
harbor run -c configs/hqbd.local.yaml -a oracle -m oracle
```

Expected: every HWE task writes `reward.txt` with `1`.

Check the CVDP baseline with the nop agent:

```bash
harbor run -c configs/hqbd.local.yaml -a nop -m nop
```

Expected: every CVDP task writes `0` because no patch is produced.

## Run CVDP

`configs/hqbd.local.yaml` runs a 5-task CVDP pilot by default:

```bash
harbor run -c configs/hqbd.local.yaml
```

Remove `n_tasks` under the CVDP entry to run all 98 tasks, or replace the glob
with a task directory name. To select a subset without editing the file, skip
`-c` and pass the selection on the command line:

```bash
harbor run --path tasks -i 'cvdp__*' -l 10 \
  -a claude-code -m '<model-id>' \
  --ae 'ANTHROPIC_BASE_URL=${ANTHROPIC_BASE_URL}' \
  --ae 'ANTHROPIC_AUTH_TOKEN=${ANTHROPIC_AUTH_TOKEN}'
```

## Run HWE

Uncomment the HWE entry under `datasets` in `configs/hqbd.local.yaml` after pulling
the matching images, then run the same config:

```bash
harbor run -c configs/hqbd.local.yaml
```

HWE tasks reset the repository to the recorded baseline, re-apply the agent
patch, and run `tb_script.sh`. The baseline already includes the case
preparation (submodules, tools) because published images run
`prepare_script.sh` at build time; it is not re-run at verification. The task
passes only when every expected fail-to-pass test prints `PASS` and
`tb_script.sh` exits 0.

## Results

Harbor writes:

```text
jobs/<job-name>/
└── <trial>/
    ├── result.json
    └── verifier/reward.txt
```

`runs/` is reserved for any later aggregate reports.

## Validation

```bash
uv run --no-project python tools/validate_dataset.py
uv run --no-project python tools/validate_tasks.py
uv run --no-project --with pyyaml python -m unittest discover -s tests -t .
```
