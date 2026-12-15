#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 3939bae6f736dec04825261d3784e58cb41579d8
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt /tmp/opentitan-apt-requirements.txt
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' /tmp/opentitan-apt-requirements.txt
  if [[ -s /tmp/opentitan-apt-requirements.txt ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < /tmp/opentitan-apt-requirements.txt
    rm -rf /var/lib/apt/lists/*
  fi
  rm -f /tmp/opentitan-apt-requirements.txt
fi

if [[ -f python-requirements.txt ]]; then
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt /tmp/opentitan-python-requirements.txt
  python - <<'PY'
from pathlib import Path
import re

path = Path("/tmp/opentitan-python-requirements.txt")
text = path.read_text(encoding="utf-8")
text = text.replace(
    "git+https://github.com/olofk/ipyxact.git@master",
    "git+https://github.com/olofk/ipyxact.git@main",
)

lines = []
for line in text.splitlines():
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
fi

mkdir -p /tools
if [[ ! -x /tools/riscv/bin/riscv32-unknown-elf-gcc ]]; then
  python ./util/get-toolchain.py -r 20190807-1
fi

if [[ ! -x /tools/verible/bin/verible-verilog-syntax ]]; then
  VERIBLE_VERSION="v0.0-3622-g07b310a3"
  OS_ARCH="linux-static-x86_64"
  curl -L "https://github.com/chipsalliance/verible/releases/download/${VERIBLE_VERSION}/verible-${VERIBLE_VERSION}-${OS_ARCH}.tar.gz" -o /tmp/verible.tar.gz
  mkdir -p /tools/verible
  tar -xzf /tmp/verible.tar.gz -C /tools/verible --strip-components=1
  rm -f /tmp/verible.tar.gz
fi

export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH
printf 'export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH\n' >/etc/profile.d/opentitan-tools.sh
