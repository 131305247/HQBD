#!/bin/bash
set -euo pipefail

cd /home/rocket-chip
git reset --hard
git clean -fdx
git checkout 206892899fb5bb601a4057168e08808151507086
git submodule sync --recursive || true
git submodule update --init chisel3 firrtl hardfloat
