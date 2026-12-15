#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 2512ca0da80635a4677c522b1f8b8b8d5bc23789
git submodule update --init --recursive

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
  echo "[WARN] apt-requirements.txt not found at 2512ca0da80635a4677c522b1f8b8b8d5bc23789; skipping repo-specific apt install"
fi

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
  echo "[ERROR] python-requirements.txt not found at 2512ca0da80635a4677c522b1f8b8b8d5bc23789"
  exit 1
fi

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
  echo "[WARN] util/get-toolchain.py not found at 2512ca0da80635a4677c522b1f8b8b8d5bc23789; skipping RISC-V toolchain install"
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

python -m pip show edalize fusesoc hjson >/dev/null
if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
  echo "[INFO] RISC-V toolchain ready: $(riscv32-unknown-elf-gcc --version | head -n1)"
else
  echo "[WARN] riscv32-unknown-elf-gcc not found after toolchain setup"
fi
