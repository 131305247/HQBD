#!/bin/bash
set -euo pipefail

cd /home/rocket-chip
git reset --hard
git clean -fdx
git checkout 4f0cdea85c8a2b849fd582ccc8497892001d06b0
git submodule sync --recursive || true

# Only the Scala/Chisel dependency chain is required for this JTAG reproducer.
# A full recursive update reaches torture/env, which uses a broken historical git:// URL.
git submodule update --init api-config-chipsalliance chisel3 firrtl hardfloat
