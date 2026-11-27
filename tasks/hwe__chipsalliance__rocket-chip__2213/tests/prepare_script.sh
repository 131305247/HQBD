#!/bin/bash
set -euo pipefail

export ROCKETCHIP_HOME=/home/rocket-chip

cd /home/rocket-chip
git reset --hard
git clean -fdx
git checkout c71c595261b275b80c0c913ec617fe488d4b01ff

# Some historical nested submodules still use git:// GitHub URLs.
# Force those fetches onto https:// so the image build remains reproducible.
git config --global url."https://github.com/".insteadOf git://github.com/

git submodule sync --recursive || true
git submodule update --init --recursive
