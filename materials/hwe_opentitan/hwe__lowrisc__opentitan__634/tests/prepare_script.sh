#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout e2dc7da55c962d5c9e76e2c06cdd24f6b8185160
git submodule update --init --recursive

# Stage 2: no additional apt packages are required for this VCS-only reproducer.

# Stage 3: skip repository Python dependencies.
# The historical python-requirements entry for ipyxact@master no longer resolves,
# and this reproducer does not invoke any Python-based OpenTitan tooling.

# Stage 4: skip RISC-V toolchain and Verible installation.
# This reproducer only relies on the preinstalled VCS toolchain in the base image.
command -v vcs >/dev/null 2>&1
