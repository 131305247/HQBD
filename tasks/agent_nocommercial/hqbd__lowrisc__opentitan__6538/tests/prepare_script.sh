#!/bin/bash
set -e

cd /home/opentitan

BASE_SHA=92e99c5d39034ef01a7841a69891b37f862976d8
PREP_DIR=/home/opentitan/.prepare

# Checkout the baseline in a clean workspace.
git reset --hard
git clean -fdx
git checkout "$BASE_SHA"
git submodule update --init --recursive

rm -rf "$PREP_DIR"
mkdir -p "$PREP_DIR"

# Install repo-provided apt dependencies when present.
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  echo "[INFO] Installing apt dependencies from apt-requirements.txt"
  cp apt-requirements.txt "$PREP_DIR/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "$PREP_DIR/apt-requirements.txt"
  if [[ -s "$PREP_DIR/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "$PREP_DIR/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  fi
fi

# Install the Python packages required by dvsim/FuseSoC flows.
if [[ -f python-requirements.txt ]]; then
  echo "[INFO] Installing Python deps from python-requirements.txt"
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt "$PREP_DIR/python-requirements.txt"
  python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prepare/python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {"types-dataclasses", "types-pkg_resources"}:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  python -m pip install -r "$PREP_DIR/python-requirements.txt" --no-warn-script-location
else
  echo "[ERROR] python-requirements.txt not found at $BASE_SHA"
  exit 1
fi

# Install the RISC-V toolchain if this revision provides the helper.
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
fi

cat > /etc/opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  if [ -d "$d" ]; then
    export PATH="$d:$PATH"
  fi
done
true
EOF

if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi

source /etc/opentitan_tools_path.sh
