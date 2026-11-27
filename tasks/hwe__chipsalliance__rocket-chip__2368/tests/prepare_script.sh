#!/bin/bash
set -euo pipefail

export NUM_JOBS="${NUM_JOBS:-4}"
export ROCKETCHIP_HOME=/home/rocket-chip
export MAKEFLAGS="-j${NUM_JOBS}"
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export PATH="$JAVA_HOME/bin:/tools/bin:/tools/verilator/bin:/tools/riscv/bin:/opt/sbt-current/bin:$PATH"
export COURSIER_CACHE=/tools/coursier
export SBT_BOOT_DIR=/tools/sbt/boot
export SBT_GLOBAL_BASE=/tools/sbt/global
export SBT_IVY_HOME=/tools/sbt/ivy

cd /home/rocket-chip
git reset --hard
git clean -fdx
git checkout 91a487368c731bbd244bba4ba93a2a278ccdb97b

git config --global url."https://github.com/".insteadOf git://github.com/
git config -f .gitmodules submodule.torture.url https://github.com/ucb-bar/riscv-torture.git || true
git submodule sync --recursive

if [[ -f torture/.gitmodules ]]; then
  git config -f torture/.gitmodules submodule.env.url https://github.com/ucb-bar/riscv-test-env.git || true
fi

git submodule sync --recursive
git submodule update --init --recursive

cd /home/rocket-chip/firrtl
timeout 1200 sbt -Dsbt.log.noformat=true publishLocal
