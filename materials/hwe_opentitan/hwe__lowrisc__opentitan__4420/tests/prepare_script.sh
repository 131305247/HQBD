#!/bin/bash
set -e

BASE_SHA="5df71536d980235d00cd7bb0cd7aa218c51d11dc"

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout "${BASE_SHA}"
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
  fi
  rm -f /tmp/opentitan-apt-requirements.txt
fi

if [[ ! -f python-requirements.txt ]]; then
  echo "[ERROR] python-requirements.txt not found at ${BASE_SHA}"
  exit 1
fi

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

if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=""
  if [[ -f util/container/Dockerfile ]]; then
    toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
  fi

  echo "[INFO] Installing RISC-V toolchain via util/get-toolchain.py"
  if [[ -n "${toolchain_version}" ]]; then
    python util/get-toolchain.py --update -r "${toolchain_version}"
  else
    python util/get-toolchain.py --update
  fi
fi

cat > /etc/opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  if [ -d "$d" ]; then
    export PATH="$d:$PATH"
  fi
done
true
EOF

if [[ -f /etc/opentitan_bash_env ]] && ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /etc/opentitan_tools_path.sh

echo "[INFO] Custom prepare stages complete"
