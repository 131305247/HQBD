#!/bin/bash
set -euo pipefail

export NOOP_HOME=/home/xiangshan
export XIANGSHAN_HOME=/home/xiangshan
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export VERILATOR_ROOT=/tools/verilator
export RISCV_HOME=/tools/riscv
export MILL_VERSION=0.9.8
export PATH="$JAVA_HOME/bin:/tools/bin:/tools/mill/bin:$PATH"

git config --global url."https://github.com/".insteadOf git://github.com/

cd /home/xiangshan
git reset --hard
git clean -fdx
git checkout 46fe32726b00efcbc3127ff270f5e474d2dc73fb
git submodule sync --recursive || true
git submodule update --init difftest fudian huancun ready-to-run rocket-chip
git -C rocket-chip submodule update --init api-config-chipsalliance hardfloat
if [ -f huancun/rocket-chip/.gitmodules ]; then
  git -C huancun/rocket-chip submodule update --init --recursive
fi

if ! /tools/mill/bin/mill-0.9.8 --version 2>/dev/null | grep -q "Mill Build Tool version 0.9.8"; then
  curl -fL --retry 3 --retry-all-errors \
    https://github.com/lihaoyi/mill/releases/download/0.9.8/0.9.8-assembly \
    -o /tools/mill/bin/mill-0.9.8
  chmod +x /tools/mill/bin/mill-0.9.8
fi
