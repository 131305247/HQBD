#!/bin/bash
set -e

cd /home/opentitan
git fetch --all
git reset --hard
git clean -fdx
git checkout 4c3ae9eaf131ebe2fb5e7f25f6430ca5bc15b3b5
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt /tmp/opentitan-apt-requirements.txt
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' /tmp/opentitan-apt-requirements.txt
  printf '%s\n' dc time >> /tmp/opentitan-apt-requirements.txt
  sort -u -o /tmp/opentitan-apt-requirements.txt /tmp/opentitan-apt-requirements.txt
  if [[ -s /tmp/opentitan-apt-requirements.txt ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < /tmp/opentitan-apt-requirements.txt
    rm -rf /var/lib/apt/lists/*
  fi
  rm -f /tmp/opentitan-apt-requirements.txt
fi

if [[ ! -f python-requirements.txt ]]; then
  echo "[ERROR] python-requirements.txt not found"
  exit 1
fi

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

toolchain_version=""
if [[ -f util/container/Dockerfile ]]; then
  toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
fi
if [[ -n "$toolchain_version" ]]; then
  python util/get-toolchain.py --update -r "$toolchain_version"
else
  python util/get-toolchain.py --update
fi

verible_version=""
if [[ -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi
if [[ -z "$verible_version" ]]; then
  echo "[ERROR] VERIBLE_VERSION not found in util/container/Dockerfile"
  exit 1
fi

rm -rf /tools/verible
mkdir -p /tools/verible
verible_urls=(
  "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz"
  "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
)
downloaded=0
for url in "${verible_urls[@]}"; do
  if curl -f -Ls -o /tmp/verible.tar.gz "$url"; then
    tar -C /tools/verible -xf /tmp/verible.tar.gz --strip-components=1
    rm -f /tmp/verible.tar.gz
    downloaded=1
    break
  fi
done
if [[ $downloaded -ne 1 ]]; then
  echo "[ERROR] Failed to download Verible ${verible_version}"
  exit 1
fi

cat > /etc/opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  [ -d "$d" ] && export PATH="$d:$PATH"
done
EOF

if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /etc/opentitan_tools_path.sh

python -m pip show edalize fusesoc hjson >/dev/null
riscv32-unknown-elf-gcc --version | head -n1
verible-verilog-lint --version | head -n1
