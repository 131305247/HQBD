#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 3b4e36e01c130d75844efe5d5b2a31502059e74c
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
PREP_ROOT="/home/opentitan/.prepare"
mkdir -p "${PREP_ROOT}"

if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt "${PREP_ROOT}/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "${PREP_ROOT}/apt-requirements.txt"
  if [[ -s "${PREP_ROOT}/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "${PREP_ROOT}/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  fi
fi

if [[ ! -f python-requirements.txt ]]; then
  echo "[ERROR] python-requirements.txt not found"
  exit 1
fi

python -m pip install -U pip "setuptools<66.0.0"
cp python-requirements.txt "${PREP_ROOT}/python-requirements.txt"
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
python -m pip install -r "${PREP_ROOT}/python-requirements.txt" --no-warn-script-location

toolchain_version=""
if [[ -f util/container/Dockerfile ]]; then
  toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
fi
if [[ -f util/get-toolchain.py ]]; then
  if [[ -n "${toolchain_version}" ]]; then
    python util/get-toolchain.py --update -r "${toolchain_version}"
  else
    python util/get-toolchain.py --update
  fi
fi

verible_version=""
if [[ -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi
if [[ -z "${verible_version}" ]]; then
  echo "[ERROR] VERIBLE_VERSION not found"
  exit 1
fi

rm -rf /tools/verible
mkdir -p /tools/verible
curl -f -Ls -o "${PREP_ROOT}/verible.tar.gz" \
  "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-20.04-focal-x86_64.tar.gz"
tar -C /tools/verible -xf "${PREP_ROOT}/verible.tar.gz" --strip-components=1

export PATH="/tools/riscv/bin:/tools/verible/bin:$PATH"
python -m pip show edalize fusesoc hjson >/dev/null
riscv32-unknown-elf-gcc --version | head -n1
verible-verilog-lint --version | head -n1
