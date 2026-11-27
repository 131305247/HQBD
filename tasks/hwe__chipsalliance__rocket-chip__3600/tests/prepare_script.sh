#!/bin/bash
set -euo pipefail

cd /home/rocket-chip

git reset --hard
git clean -fdx
git checkout 224b91fc18761e7f6fa13831ac1cc46a36abec8e
git submodule sync --recursive || true
git submodule update --init --recursive

LOCAL_ROOT=/home/rocket-chip/.local
MILL_VERSION=0.11.7
FIRTOOL_VERSION=1.38.0
MILL_BIN="$LOCAL_ROOT/bin/mill"
FIRTOOL_ROOT="$LOCAL_ROOT/tools/firtool-$FIRTOOL_VERSION"
VERILATOR_FIX_ROOT="$LOCAL_ROOT/verilator-fixed"

mkdir -p "$LOCAL_ROOT/bin" "$LOCAL_ROOT/tools"

if [ ! -x "$MILL_BIN" ]; then
  curl -L "https://github.com/com-lihaoyi/mill/releases/download/$MILL_VERSION/$MILL_VERSION" -o "$MILL_BIN"
  chmod +x "$MILL_BIN"
fi

if [ ! -x "$FIRTOOL_ROOT/bin/firtool" ]; then
  rm -rf "$FIRTOOL_ROOT"
  curl -L "https://github.com/llvm/circt/releases/download/firtool-$FIRTOOL_VERSION/firrtl-bin-ubuntu-20.04.tar.gz" | tar -xz -C "$LOCAL_ROOT/tools"
fi

if [ ! -x "$VERILATOR_FIX_ROOT/bin/verilator_includer" ]; then
  rm -rf "$VERILATOR_FIX_ROOT"
  mkdir -p "$VERILATOR_FIX_ROOT/bin"
  ln -snf /tools/verilator/include "$VERILATOR_FIX_ROOT/include"
  for tool in verilator verilator_bin verilator_bin_dbg verilator_coverage verilator_coverage_bin_dbg verilator_gantt verilator_profcfunc; do
    ln -snf "/tools/verilator/bin/$tool" "$VERILATOR_FIX_ROOT/bin/$tool"
  done
  curl -L "https://raw.githubusercontent.com/verilator/verilator/v4.210/bin/verilator_includer" -o "$VERILATOR_FIX_ROOT/bin/verilator_includer"
  chmod +x "$VERILATOR_FIX_ROOT/bin/verilator_includer"
fi
