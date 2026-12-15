#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 102a025741e5371077259cd4052aebd31f0e4074
git submodule update --init --recursive

# Stage 2-4: this standalone VCS flow does not need repo Python deps, RISC-V
# toolchains, or Verible. The default prepare flow for this commit attempts to
# fetch Verible v0.0-1213-g9e5c085 from GitHub, but that archive now returns
# 404, so keep the environment to the minimal checkout required by tb_script.sh.
