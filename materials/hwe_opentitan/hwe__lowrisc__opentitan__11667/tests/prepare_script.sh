#!/bin/bash
set -euo pipefail

cd /home/opentitan

BASE_SHA="0f5611182ec6c4bd127b72fe032d24bcd809a15e"
DOCKERFILE="util/container/Dockerfile"
PY_REQ_FILTERED="/tmp/opentitan-python-requirements.filtered.txt"
APT_REQ_FILTERED="/tmp/opentitan-apt-requirements.filtered.txt"

git fetch --all --tags --prune
git checkout -f "$BASE_SHA"
git clean -fd
git submodule update --init --recursive

if [ -f apt-requirements.txt ]; then
  awk '
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*$/ { next }
    {
      sub(/[[:space:]]*#.*/, "", $0)
      if (length($0)) print
    }
  ' apt-requirements.txt > "$APT_REQ_FILTERED"
  if [ -s "$APT_REQ_FILTERED" ]; then
    apt-get update
    xargs -a "$APT_REQ_FILTERED" apt-get install -y
  fi
fi

python3 -m pip install --root-user-action ignore -U pip "setuptools<66.0.0"
grep -v '^types-pkg_resources$' python-requirements.txt > "$PY_REQ_FILTERED"
python3 -m pip install --root-user-action ignore -r "$PY_REQ_FILTERED"

RISCV_TOOLCHAIN_TAR_VERSION="$(awk -F= '/^ARG RISCV_TOOLCHAIN_TAR_VERSION=/{print $2}' "$DOCKERFILE")"
VERIBLE_VERSION="$(awk -F= '/^ARG VERIBLE_VERSION=/{print $2}' "$DOCKERFILE")"

if [ ! -x /tools/riscv/bin/riscv32-unknown-elf-gcc ]; then
  python3 util/get-toolchain.py -r "$RISCV_TOOLCHAIN_TAR_VERSION"
fi

if [ ! -x /tools/verible/bin/verible-verilog-syntax ]; then
  rm -rf /tools/verible
  mkdir -p /tools/verible
  for asset in \
    "verible-${VERIBLE_VERSION}-linux-static-x86_64.tar.gz" \
    "verible-${VERIBLE_VERSION}-Ubuntu-22.04-jammy-x86_64.tar.gz" \
    "verible-${VERIBLE_VERSION}-Ubuntu-20.04-focal-x86_64.tar.gz" \
    "verible-${VERIBLE_VERSION}-Ubuntu-18.04-bionic-x86_64.tar.gz"
  do
    url="https://github.com/chipsalliance/verible/releases/download/${VERIBLE_VERSION}/${asset}"
    if curl -f -Ls -o /tmp/verible.tar.gz "$url"; then
      tar -C /tools/verible -xf /tmp/verible.tar.gz --strip-components=1
      rm -f /tmp/verible.tar.gz
      break
    fi
  done
fi

BASH_ENV_FILE="${BASH_ENV:-/root/.bashrc}"
touch "$BASH_ENV_FILE"
if ! grep -q '/tools/riscv/bin:/tools/verible/bin' "$BASH_ENV_FILE"; then
  printf '\nexport PATH=/tools/riscv/bin:/tools/verible/bin:$PATH\n' >> "$BASH_ENV_FILE"
fi
export PATH="/tools/riscv/bin:/tools/verible/bin:$PATH"
