#!/bin/bash
set -euo pipefail

cd /home/rocket-chip

BASE_SHA=b2ee5e7d384febd087ded8a2995fda83d8d9cec0
WORKDIR=/home/rocket-chip/.pr542
FESVR_PREFIX="$WORKDIR/fesvr-install"
JOBS=2

export RISCV=/tools/riscv
export RISCV_HOME=/tools/riscv
export VERILATOR_ROOT=/tools/verilator
export JAVA_HOME=/opt/jdk8
export PATH="$JAVA_HOME/bin:$RISCV/bin:$PATH"
export JAVA_TOOL_OPTIONS="${JAVA_TOOL_OPTIONS:+$JAVA_TOOL_OPTIONS }-XX:+IgnoreUnrecognizedVMOptions"

git checkout -f "$BASE_SHA"
git submodule sync --recursive
git submodule update --init chisel3 firrtl hardfloat riscv-tools
git -C riscv-tools submodule sync --recursive
git -C riscv-tools submodule update --init riscv-fesvr riscv-tests
git -C riscv-tools/riscv-tests submodule sync --recursive
git -C riscv-tools/riscv-tests submodule update --init env

mkdir -p "$WORKDIR"

if grep -q 'const string& name' csrc/verilator.h; then
  sed -i 's/const string& name/const std::string\& name/' csrc/verilator.h
fi

if [ ! -f "$FESVR_PREFIX/lib/libfesvr.so" ] && [ ! -f "$FESVR_PREFIX/lib/libfesvr.a" ]; then
  mkdir -p riscv-tools/riscv-fesvr/build
  (
    cd riscv-tools/riscv-fesvr/build
    ../configure --prefix="$FESVR_PREFIX"
    make -j"$JOBS"
    make install
  )
fi

make -C emulator -j"$JOBS" \
  PROJECT=rocketchip \
  CONFIG=DefaultConfig \
  INSTALLED_VERILATOR="$VERILATOR_ROOT/bin/verilator" \
  CXXFLAGS="-O1 -I$FESVR_PREFIX/include -I/home/rocket-chip/riscv-tools/riscv-fesvr" \
  LDFLAGS="-L$FESVR_PREFIX/lib -Wl,-rpath,$FESVR_PREFIX/lib -lfesvr -lpthread"
