#!/bin/bash
set -euo pipefail

source /etc/rocket_chip_bash_env || true

export NUM_JOBS="${NUM_JOBS:-4}"
export MAKEFLAGS="-j${NUM_JOBS}"
export JAVA_HOME=/opt/jdk8
export RISCV=/tools/riscv
export VERILATOR_ROOT=/tools/verilator
export PATH="$JAVA_HOME/bin:/tools/bin:/tools/verilator/bin:/tools/riscv/bin:/opt/sbt-current/bin:$PATH"
export COURSIER_CACHE="${COURSIER_CACHE:-/tools/coursier}"
export SBT_BOOT_DIR="${SBT_BOOT_DIR:-/tools/sbt/boot}"
export SBT_GLOBAL_BASE="${SBT_GLOBAL_BASE:-/tools/sbt/global}"
export SBT_IVY_HOME="${SBT_IVY_HOME:-/tools/sbt/ivy}"

cd /home/rocket-chip
git reset --hard
git clean -fdx
git checkout 4eb261c895b7b1ad5d1ae0092c6bf0fcec8addd8

# This reproducer only needs the core Chisel/FIRRTL submodules.
git submodule sync -- chisel3 firrtl hardfloat || true
git submodule update --init chisel3 firrtl hardfloat

if [[ ! -f firrtl/utils/bin/firrtl.jar ]]; then
  (
    cd firrtl
    java -Dsbt.log.noformat=true -Xmx3G -Xss8M -jar /home/rocket-chip/sbt-launch.jar assembly
  )
fi

mkdir -p lib chisel3/lib
cp -f firrtl/utils/bin/firrtl.jar lib/firrtl.jar
cp -f firrtl/utils/bin/firrtl.jar chisel3/lib/firrtl.jar

# Warm the root project's dependencies once at image build time.
java -Dsbt.log.noformat=true -Xmx3G -Xss8M -jar /home/rocket-chip/sbt-launch.jar update
