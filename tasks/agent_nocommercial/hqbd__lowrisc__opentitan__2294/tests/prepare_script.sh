#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout ec0e2f743547ffc811cb427734e8c18560479880
git submodule update --init --recursive

echo "[INFO] Baseline checkout ready for direct VCS reproduction"
