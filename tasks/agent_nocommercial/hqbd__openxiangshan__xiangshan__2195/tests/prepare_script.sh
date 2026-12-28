#!/bin/bash
set -euo pipefail

export NOOP_HOME=/home/xiangshan
export XIANGSHAN_HOME=/home/xiangshan
export RISCV_HOME=/tools/riscv
export JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
export MILL_VERSION=0.9.8
export PATH="$JAVA_HOME/bin:/tools/bin:/tools/mill/bin:$RISCV_HOME/bin:$PATH"

cd /home/xiangshan
git reset --hard
git clean -fdx

if ! git cat-file -e f2275e9c5b04997cd494ca44164dc626e846e88b^{commit} 2>/dev/null; then
  git fetch --no-tags --depth=5000 origin pull/2195/head:refs/remotes/origin/pr-2195
fi

git checkout f2275e9c5b04997cd494ca44164dc626e846e88b
git submodule sync --recursive || true
git submodule update --init --recursive

/usr/local/bin/install-mill-version "$MILL_VERSION" >/dev/null 2>&1 || true
