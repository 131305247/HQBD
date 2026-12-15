#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout d3914e529edc17ad0f2389f1b2ec2633105c1706
git submodule update --init --recursive

# Stage 2: install repository apt dependencies (if present)
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  echo "[INFO] Installing apt dependencies from apt-requirements.txt"
  cp apt-requirements.txt /tmp/opentitan-apt-requirements.txt
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' /tmp/opentitan-apt-requirements.txt
  if [[ -s /tmp/opentitan-apt-requirements.txt ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < /tmp/opentitan-apt-requirements.txt
    rm -rf /var/lib/apt/lists/*
  else
    echo "[INFO] apt-requirements.txt is empty after filtering comments"
  fi
  rm -f /tmp/opentitan-apt-requirements.txt
else
  echo "[WARN] apt-requirements.txt not found at base SHA; skipping repo-specific apt install"
fi

# Stage 3: install project-specific Python dependencies from the checked-out repo
if [[ -f python-requirements.txt ]]; then
  echo "[INFO] Installing Python deps from python-requirements.txt"
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt /tmp/opentitan-python-requirements.txt
  python - <<'PY'
from pathlib import Path
import re

path = Path("/tmp/opentitan-python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {
        "types-dataclasses",
        "types-pkg_resources",
    }:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  python -m pip install -r /tmp/opentitan-python-requirements.txt --no-warn-script-location
  rm -f /tmp/opentitan-python-requirements.txt
else
  echo "[ERROR] python-requirements.txt not found at base SHA"
  exit 1
fi

# Stage 4: install RISC-V toolchain + Verible, then persist their PATH
if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=""
  if [[ -f util/container/Dockerfile ]]; then
    toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
  fi

  echo "[INFO] Installing RISC-V toolchain via util/get-toolchain.py"
  if [[ -n "$toolchain_version" ]]; then
    python util/get-toolchain.py --update -r "$toolchain_version"
  else
    echo "[WARN] RISCV_TOOLCHAIN_TAR_VERSION not found; falling back to util/get-toolchain.py defaults"
    python util/get-toolchain.py --update
  fi
else
  echo "[WARN] util/get-toolchain.py not found at base SHA; skipping RISC-V toolchain install"
fi

verible_version=""
if [[ -f hw/tool_requirements.py ]]; then
  verible_version="$(python - <<'PY'
from pathlib import Path

ns = {}
exec(Path("hw/tool_requirements.py").read_text(encoding="utf-8"), ns)
reqs = ns.get("__TOOL_REQUIREMENTS__", {})
entry = reqs.get("verible", "")
if isinstance(entry, dict):
    print(entry.get("min_version", ""))
elif isinstance(entry, str):
    print(entry)
PY
)"
fi
if [[ -z "$verible_version" && -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -n "$verible_version" ]]; then
  echo "[INFO] Installing Verible ${verible_version}"
  rm -rf /tools/verible
  mkdir -p /tools/verible
  verible_url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
  if curl -f -Ls -o /tmp/verible.tar.gz "${verible_url}"; then
    tar -C /tools/verible -xf /tmp/verible.tar.gz --strip-components=1
    rm -f /tmp/verible.tar.gz
  else
    echo "[WARN] Failed to download Verible from ${verible_url}; continuing without Verible"
    rm -f /tmp/verible.tar.gz
  fi
else
  echo "[WARN] Unable to determine Verible version from hw/tool_requirements.py or util/container/Dockerfile"
fi

cat > /etc/opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  if [ -d "$d" ]; then
    export PATH="$d:$PATH"
  fi
done
EOF

if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /etc/opentitan_tools_path.sh

if ! python -m pip show edalize fusesoc hjson >/dev/null; then
  echo "[WARN] One or more Python DV dependencies are not visible via pip show"
fi
if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
  riscv_gcc_version="$(riscv32-unknown-elf-gcc --version 2>/dev/null | head -n1 || true)"
  if [[ -n "$riscv_gcc_version" ]]; then
    echo "[INFO] RISC-V toolchain ready: ${riscv_gcc_version}"
  else
    echo "[WARN] Failed to query RISC-V toolchain version"
  fi
else
  echo "[WARN] riscv32-unknown-elf-gcc not found after Stage 4"
fi
if command -v verible-verilog-lint >/dev/null 2>&1; then
  verible_lint_version="$(verible-verilog-lint --version 2>/dev/null | head -n1 || true)"
  if [[ -n "$verible_lint_version" ]]; then
    echo "[INFO] Verible ready: ${verible_lint_version}"
  else
    echo "[WARN] Failed to query Verible version"
  fi
else
  echo "[WARN] verible-verilog-lint not found after Stage 4"
fi
