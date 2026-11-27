#!/bin/bash

set -euo pipefail

cd /home/cva6
git reset --hard
git clean -fdx
git checkout f3d2ec446150b06c7a1a67e8b24aa0eeb4aaf83c
git submodule sync --recursive
git submodule update --init --recursive

if [ -f /etc/cva6_tools_path.sh ]; then
  source /etc/cva6_tools_path.sh
fi
