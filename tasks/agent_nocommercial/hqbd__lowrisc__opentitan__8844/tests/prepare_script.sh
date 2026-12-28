#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout d78bbfc36b307818544375add4dacb9f1c0dd65f
git submodule update --init --recursive

# Stage 2: install repository apt dependencies (if present)
export DEBIAN_FRONTEND=noninteractive
PREP_TMP=/home/opentitan/.prepare_tmp
rm -rf "$PREP_TMP"
mkdir -p "$PREP_TMP"

if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt "$PREP_TMP/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "$PREP_TMP/apt-requirements.txt"
  if [[ -s "$PREP_TMP/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "$PREP_TMP/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  fi
fi

# Stage 3: install project-specific Python dependencies
python -m pip install -U pip "setuptools<66.0.0"
cp python-requirements.txt "$PREP_TMP/python-requirements.txt"
python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prepare_tmp/python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {"types-dataclasses", "types-pkg_resources"}:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
python -m pip install -r "$PREP_TMP/python-requirements.txt" --no-warn-script-location

# Stage 4: install RISC-V toolchain + Verible, then persist their PATH
toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"

python util/get-toolchain.py --update -r "$toolchain_version"

rm -rf /tools/verible
mkdir -p /tools/verible
curl -f -Ls -o "$PREP_TMP/verible.tar.gz" \
  "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz"
tar -C /tools/verible -xf "$PREP_TMP/verible.tar.gz" --strip-components=1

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

rm -rf "$PREP_TMP"
