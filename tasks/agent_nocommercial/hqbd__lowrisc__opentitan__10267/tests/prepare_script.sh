#!/bin/bash
set -euo pipefail

cd /home/opentitan

# Stage 1: checkout the requested baseline and sync submodules.
git checkout -f dc15a395a70512b74dc56a4d2839db7fe1784a3b
git submodule update --init --recursive

# Stage 2: no extra apt packages are needed for this standalone VCS reproducer.
# The base image already contains the compiler and system packages it uses.

# Stage 3: intentionally skip python-requirements installation.
# This commit's python-requirements.txt contains a legacy VCS-style URL requirement
# (`#egg=fusesoc >= ...`) that modern pip rejects, and this reproducer does not
# invoke Python tooling such as dvsim.py or fusesoc.

# Stage 4: no RISC-V toolchain or Verible setup is needed for this reproducer.
# The test only compiles a small standalone VCS testbench against local RTL.
