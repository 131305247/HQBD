#!/bin/bash
set -euo pipefail

BASE_SHA="faab4c52b820fc5121890174e512c23b61b9a722"
PREP_DIR="/home/opentitan/.prepare"

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout "${BASE_SHA}"
git submodule update --init --recursive

rm -rf "${PREP_DIR}"
mkdir -p "${PREP_DIR}"

export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt "${PREP_DIR}/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "${PREP_DIR}/apt-requirements.txt"
  if [[ -s "${PREP_DIR}/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "${PREP_DIR}/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  fi
fi

if [[ ! -f python-requirements.txt ]]; then
  echo "[ERROR] python-requirements.txt not found at ${BASE_SHA}"
  exit 1
fi

python -m pip install -U pip "setuptools<66.0.0"
cp python-requirements.txt "${PREP_DIR}/python-requirements.txt"
python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prepare/python-requirements.txt")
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
python -m pip install -r "${PREP_DIR}/python-requirements.txt" --no-warn-script-location

toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
if [[ -n "${toolchain_version}" ]]; then
  python util/get-toolchain.py --update -r "${toolchain_version}"
else
  python util/get-toolchain.py --update
fi

verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
if [[ -n "${verible_version}" ]]; then
  rm -rf /tools/verible
  mkdir -p /tools/verible
  curl -f -Ls -o "${PREP_DIR}/verible.tar.gz" \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz"
  tar -C /tools/verible -xf "${PREP_DIR}/verible.tar.gz" --strip-components=1
  rm -f "${PREP_DIR}/verible.tar.gz"
fi

cat > /home/opentitan/.opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  [ -d "$d" ] && export PATH="$d:$PATH"
done
EOF

if ! grep -q "/home/opentitan/.opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /home/opentitan/.opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /home/opentitan/.opentitan_tools_path.sh

python -m pip show edalize fusesoc hjson >/dev/null
riscv32-unknown-elf-gcc --version | head -n1
verible-verilog-lint --version | head -n1
