#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace and update submodules.
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout fffa53a98af538c5a402e06de84243dfe7769610
git submodule update --init --recursive

PREP_DIR="/home/opentitan/.prep_9343"
rm -rf "$PREP_DIR"
mkdir -p "$PREP_DIR"

# Stage 2: install repository apt dependencies.
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt "$PREP_DIR/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "$PREP_DIR/apt-requirements.txt"
  if [[ -s "$PREP_DIR/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "$PREP_DIR/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  fi
fi

# Stage 3: install project-specific Python dependencies.
if [[ -f python-requirements.txt ]]; then
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt "$PREP_DIR/python-requirements.txt"
  python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prep_9343/python-requirements.txt")
lines = []
for raw_line in path.read_text(encoding="utf-8").splitlines():
    line = raw_line.rstrip()
    stripped = line.strip()
    if stripped in {
        "types-dataclasses",
        "types-pkg_resources",
    }:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s*[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  python -m pip install -r "$PREP_DIR/python-requirements.txt" --no-warn-script-location
else
  echo "python-requirements.txt not found at base commit" >&2
  exit 1
fi

# Stage 4: install the RISC-V toolchain and Verible using versions from the
# checked-out container Dockerfile for this commit.
toolchain_version=""
if [[ -f util/container/Dockerfile ]]; then
  toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -f util/get-toolchain.py ]]; then
  if [[ -n "$toolchain_version" ]]; then
    python util/get-toolchain.py --update -r "$toolchain_version"
  else
    python util/get-toolchain.py --update
  fi
fi

verible_version=""
if [[ -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -n "$verible_version" ]]; then
  case "$verible_version" in
    v*) verible_tar="verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz" ;;
    *) verible_tar="verible-${verible_version}-linux-static-x86_64.tar.gz" ;;
  esac
  rm -rf /tools/verible
  mkdir -p /tools/verible
  curl -f -Ls -o "$PREP_DIR/verible.tar.gz" \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/${verible_tar}"
  tar -C /tools/verible -xf "$PREP_DIR/verible.tar.gz" --strip-components=1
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
command -v riscv32-unknown-elf-gcc >/dev/null
command -v verible-verilog-lint >/dev/null
