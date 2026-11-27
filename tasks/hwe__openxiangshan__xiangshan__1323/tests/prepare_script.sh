#!/bin/bash
set -euo pipefail

export NOOP_HOME=/home/xiangshan
export XIANGSHAN_HOME=/home/xiangshan

cd /home/xiangshan
git reset --hard
git clean -fdx
git checkout b6358f8fdca9b3c1c2bc6904b72859aeddb696e7

git config --global --unset-all url."https://github.com/".insteadOf || true
git config --global --add url."https://github.com/".insteadOf git@github.com:
git config --global --add url."https://github.com/".insteadOf git://github.com/
git config --global --add url."https://github.com/".insteadOf ssh://git@github.com/

git submodule sync --recursive || true
GIT_TERMINAL_PROMPT=0 git submodule update --init --recursive

export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export PATH="$JAVA_HOME/bin:/tools/bin:/tools/mill/bin:$PATH"
/usr/local/bin/install-mill-version 0.9.8

if [[ -f /tools/verilator/share/verilator/bin/verilator_includer ]]; then
  ln -sfn /tools/verilator/share/verilator/bin/verilator_includer /tools/verilator/bin/verilator_includer
fi
if [[ -d /tools/verilator/share/verilator/include ]]; then
  ln -sfn /tools/verilator/share/verilator/include /tools/verilator/include
fi
