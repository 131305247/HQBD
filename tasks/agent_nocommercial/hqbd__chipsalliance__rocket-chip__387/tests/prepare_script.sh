#!/bin/bash
set -euo pipefail

cd /home/rocket-chip
git reset --hard
git clean -fdx
git checkout b6bc6b7a4d09ef8c9e60506784f2c248d36bf281

# This case only needs the Scala/FIRRTL dependency tree plus the top-level
# optional directories referenced by older rocket-chip builds. Avoid a fully
# recursive submodule checkout because torture/env still uses a dead git:// URL.
git submodule sync --recursive -- \
  chisel3 \
  context-dependent-environments \
  firrtl \
  hardfloat \
  riscv-tools \
  torture || true

git submodule update --init -- \
  chisel3 \
  context-dependent-environments \
  firrtl \
  hardfloat \
  riscv-tools \
  torture

git submodule update --init --recursive -- \
  chisel3 \
  context-dependent-environments \
  firrtl \
  hardfloat
