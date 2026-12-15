#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 4602e75bee8bc1299bbbd61c02f348fd6b5a8b12
git submodule update --init --recursive

# Stage 2: no additional system packages are required for this VCS-only reproducer.
export DEBIAN_FRONTEND=noninteractive

# Stage 3: no additional Python packages are required for this VCS-only reproducer.

# Stage 4: no additional toolchains are required for this VCS-only reproducer.
