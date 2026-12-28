#!/bin/bash
set -euo pipefail

export NUM_JOBS="${NUM_JOBS:-4}"

cd /home/xiangshan

git reset --hard
git clean -fdx
git checkout 56695d826f653a25b809fecd86caec5a9f2d2b95

# Historical XiangShan submodule URLs under RISCVERS are not anonymously cloneable
# in the base image. Rewrite them to public mirrors before top-level submodule init.
git config -f .gitmodules submodule.rocket-chip.url https://github.com/chipsalliance/rocket-chip.git
git config -f .gitmodules submodule.berkeley-hardfloat.url https://github.com/ucb-bar/berkeley-hardfloat.git
git config -f .gitmodules submodule.block-inclusivecache-sifive.url https://github.com/OpenXiangShan/block-inclusivecache-sifive.git
git config -f .gitmodules submodule.timingScripts.url https://github.com/OpenXiangShan/timingScripts.git
git submodule sync --recursive || true

# Only top-level submodules are needed for this benchmark's Mill build.
git submodule update --init --jobs "${NUM_JOBS}"
