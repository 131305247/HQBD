#!/bin/bash
set -euo pipefail

cd /home/rocket-chip

git reset --hard
git clean -fdx
git checkout 023f116338ffe4e59fc27f9832119c2bd7899748

# Older nested submodules still reference git:// URLs.
git config --global url.https://github.com/.insteadOf git://github.com/
git submodule sync --recursive || true

# This reproducer only needs the build-critical submodules.
git submodule update --init --recursive chisel3 firrtl hardfloat
