#!/bin/bash
set -euo pipefail

cd /home/rocket-chip

BASE_SHA="c9d851f2ffd9bfee52d3354b6b2e65ba225facb9"

export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export PATH="$JAVA_HOME/bin:$PATH"
export RISCV="${RISCV:-/tools/riscv}"
export RISCV_HOME="${RISCV_HOME:-$RISCV}"
export VERILATOR_ROOT="${VERILATOR_ROOT:-/tools/verilator}"

git checkout -f "$BASE_SHA"
git submodule sync -- api-config-chipsalliance chisel3 firrtl hardfloat
git submodule update --init api-config-chipsalliance chisel3 firrtl hardfloat

cd /home/rocket-chip/firrtl
sbt -batch -Dsbt.log.noformat=true publishLocal
