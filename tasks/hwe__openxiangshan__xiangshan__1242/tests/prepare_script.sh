#!/bin/bash
set -euo pipefail

cd /home/xiangshan

git reset --hard
git clean -fdx
git checkout 5551d3252b62b82ff2fde260cb69419adf5e768a

git config --global --unset-all url.https://github.com/.insteadOf || true
git config --global --add url.https://github.com/.insteadOf git://github.com/
git config --global --add url.https://github.com/.insteadOf git@github.com:
git config --global --add url.https://github.com/.insteadOf ssh://git@github.com/

git submodule sync --recursive || true
git submodule update --init --recursive
