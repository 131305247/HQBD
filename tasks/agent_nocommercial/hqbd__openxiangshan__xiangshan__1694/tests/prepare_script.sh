#!/bin/bash
set -euo pipefail

cd /home/xiangshan

BASE_SHA="19747fcc3776d3cf9ef9816e8e4659abc648411d"

# This commit needs a partial submodule checkout because one legacy recursive
# submodule path under rocket-chip/torture/env uses an unreachable git:// URL.
git config --global url.https://github.com/.insteadOf git://github.com/

git checkout -f "$BASE_SHA"
git submodule sync --recursive

git submodule update --init --force difftest fudian huancun ready-to-run rocket-chip

git -C fudian submodule sync --recursive
git -C fudian submodule update --init --force berkeley-softfloat-3 berkeley-testfloat-3

git -C huancun submodule sync --recursive
git -C huancun submodule update --init --force rocket-chip
git -C huancun/rocket-chip submodule sync --recursive
git -C huancun/rocket-chip submodule update --init --force api-config-chipsalliance chisel3 firrtl hardfloat

git -C rocket-chip submodule sync --recursive
git -C rocket-chip submodule update --init --force api-config-chipsalliance hardfloat

rm -rf /home/xiangshan/.hqbd-loadunit-replay
rm -f /home/xiangshan/src/test/scala/xiangshan/mem/LoadUnitReplayFromFetch*.scala
