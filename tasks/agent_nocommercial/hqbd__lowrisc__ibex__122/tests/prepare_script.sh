#!/bin/bash
set -euo pipefail

cd /home/ibex

git checkout -f c84ca25755a701c2246276d099065f7a211c3283
git submodule sync --recursive
git submodule update --init --recursive

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y g++ make verilator

echo 'export PATH="/usr/bin:$PATH"' > /etc/profile.d/ibex-verilator.sh
. /etc/profile.d/ibex-verilator.sh

echo "BASELINE_COMMIT=$(git rev-parse HEAD)"
