#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 7f370448c49554cd239205f9056cd67b3c1a48f5
git submodule update --init --recursive

# Stage 2: no extra apt packages are needed for this direct VCS testcase.
echo "[INFO] Skipping repo-specific apt install for this testcase"

# Stage 3: install the project Python requirements needed by dvsim.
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
  echo "[ERROR] python-requirements.txt not found at 7f370448c49554cd239205f9056cd67b3c1a48f5"
  exit 1
fi

# Stage 4: install the RISC-V toolchain needed by the OTBN smoke build.
if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=""
  if [[ -f util/container/Dockerfile ]]; then
    toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
  fi

  echo "[INFO] Installing RISC-V toolchain via util/get-toolchain.py"
  if [[ -n "$toolchain_version" ]]; then
    python util/get-toolchain.py --update -r "$toolchain_version"
  else
    python util/get-toolchain.py --update
  fi
else
  echo "[ERROR] util/get-toolchain.py not found at 7f370448c49554cd239205f9056cd67b3c1a48f5"
  exit 1
fi

# Persist tool paths in a shell-safe way.
cat > /etc/opentitan_tools_path.sh <<'EOF'
if [ -d /tools/riscv/bin ]; then
  export PATH="/tools/riscv/bin:$PATH"
fi
if [ -d /tools/verible/bin ]; then
  export PATH="/tools/verible/bin:$PATH"
fi
true
EOF

if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /etc/opentitan_tools_path.sh

python -m pip show edalize fusesoc hjson >/dev/null
command -v riscv32-unknown-elf-gcc >/dev/null
