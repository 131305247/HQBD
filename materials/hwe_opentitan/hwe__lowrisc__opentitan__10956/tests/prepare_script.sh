#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 5ee89951047ce0f3efe6a3b663451c20305e6faf
git submodule update --init --recursive

# No extra build-time dependencies are required for this VCS-only reproducer.
