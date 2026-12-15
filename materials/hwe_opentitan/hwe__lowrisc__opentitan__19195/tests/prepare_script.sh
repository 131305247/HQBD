#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout cf62de118dbde9482064c2d1e28b13e5dc3bfc71
git submodule update --init --recursive

# This reproducer compiles usb_fs_rx directly with the preinstalled VCS flow.
# Skip the repo-level apt / Python / toolchain / Verible setup because the
# default Verible URL for this commit's Dockerfile version now returns HTTP 404,
# while this test does not require Verible or the RISC-V toolchain.
if ! command -v vcs >/dev/null 2>&1; then
  echo "[ERROR] vcs not found in PATH"
  exit 1
fi

echo "[INFO] Using preinstalled VCS at $(command -v vcs)"
