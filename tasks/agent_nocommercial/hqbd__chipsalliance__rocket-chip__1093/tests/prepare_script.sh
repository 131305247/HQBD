#!/bin/bash
set -euo pipefail

cd /home/rocket-chip

git checkout -f bdda2cb1451a8dc40de28b662d1413c549c6a393
git submodule deinit -f --all || true
rm -rf riscv-tools torture
git submodule update --init chisel3 firrtl hardfloat

export JAVA_HOME=/opt/jdk8
export PATH="$JAVA_HOME/bin:$PATH"
export RISCV=/tools/riscv
export RISCV_HOME=/tools/riscv
export VERILATOR_ROOT=/tools/verilator

cd /home/rocket-chip/firrtl
"$JAVA_HOME/bin/java" \
  -Dfile.encoding=UTF-8 \
  -Dsbt.log.noformat=true \
  -Xms1024m \
  -Xmx2048m \
  -Xss8M \
  -XX:MaxPermSize=256M \
  -jar /home/rocket-chip/sbt-launch.jar \
  "publishLocal"
