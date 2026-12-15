#!/bin/bash
set -e

cd /home/opentitan
git fetch --all
git reset --hard
git clean -fdx
git checkout e34ccdc62e89fef3fbb7382bba64d4bb4817150c
git submodule update --init --recursive

echo "[INFO] Custom prepare for PR 602: source checkout is sufficient for the VCS-based reproducer"
