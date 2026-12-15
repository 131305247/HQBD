#!/bin/bash
set -euo pipefail

cd /home/rocket-chip

export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export PATH="$JAVA_HOME/bin:$PATH"
export RISCV=/tools/riscv
export RISCV_HOME=/tools/riscv

git checkout -f 18792a889d6174feee58e80696e8589831026502
git submodule sync --recursive
git submodule update --init chisel3 firrtl hardfloat
