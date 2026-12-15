#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 2023653b220d6fd4dde5fd9055a6ee5eb0802f2b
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
  echo "[WARN] apt-requirements.txt not found at base_sha; skipping repo-specific apt install"
fi

# Stage 3: install project-specific Python dependencies
python -m pip install -U pip "setuptools<66.0.0"
if [[ -f python-requirements.txt ]]; then
  echo "[INFO] Installing Python deps from python-requirements.txt"
  cp python-requirements.txt /tmp/opentitan-python-requirements.txt
  python - <<'PY'
from pathlib import Path
import re

path = Path("/tmp/opentitan-python-requirements.txt")
lines = []
for raw in path.read_text(encoding="utf-8").splitlines():
    line = raw.strip()
    if not line or line.startswith("#"):
        continue
    # Runtime does not require typing stubs, and some legacy stubs are no longer published.
    if line.startswith("types-"):
        continue
    line = re.sub(r"git\+https://github.com/lowRISC/hjson.git@python3", "hjson>=3,<4", line)
    line = re.sub(r"\bmako\s*==\s*0\.9\.1\b", "mako>=1.0,<2", line, flags=re.IGNORECASE)
    lines.append(line)
path.write_text("\n".join(lines) + ("\n" if lines else ""), encoding="utf-8")
PY
  python -m pip install -r /tmp/opentitan-python-requirements.txt
  rm -f /tmp/opentitan-python-requirements.txt
else
  echo "[WARN] python-requirements.txt not found at base_sha; skipping Python dependency install"
fi

# Stage 4: install RISC-V toolchain and Verible based on the checked-out Dockerfile
toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
if [[ -n "${toolchain_version}" ]]; then
  python util/get-toolchain.py -r "${toolchain_version}"
else
  python util/get-toolchain.py
fi

verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
if [[ -n "${verible_version}" ]]; then
  curl -f -Ls -o /tmp/verible.tar.gz \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz"
  mkdir -p /tools/verible
  tar -C /tools/verible -xf /tmp/verible.tar.gz --strip-components=1
  rm -f /tmp/verible.tar.gz
fi

printf 'export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH\n' > /etc/profile.d/opentitan-tools-path.sh
