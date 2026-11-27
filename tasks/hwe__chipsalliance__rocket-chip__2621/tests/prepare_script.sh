#!/bin/bash
set -euo pipefail

cd /home/rocket-chip

export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export PATH="$JAVA_HOME/bin:$PATH"
export VERILATOR_ROOT=/tools/verilator
export RISCV=/tools/riscv
export RISCV_HOME=/tools/riscv
export SBT_OPTS="${SBT_OPTS:+$SBT_OPTS }-Dsbt.log.noformat=true"

BASE_SHA=cfa1d63a2fcc65f3a1fdb03f3478254cd318e60d

# Older torture submodules are not needed for this Scala API reproducer and
# can fail to initialize in this environment.
git config --global url.https://github.com/.insteadOf git://github.com/

git checkout --detach "$BASE_SHA"
git reset --hard "$BASE_SHA"
git clean -ffd

git submodule sync --recursive
git submodule deinit -f --all || true
rm -rf api-config-chipsalliance chisel3 firrtl hardfloat torture \
  .git/modules/api-config-chipsalliance .git/modules/chisel3 \
  .git/modules/firrtl .git/modules/hardfloat .git/modules/torture
git submodule update --init api-config-chipsalliance chisel3 firrtl hardfloat

(
  cd firrtl
  sbt publishLocal
)
