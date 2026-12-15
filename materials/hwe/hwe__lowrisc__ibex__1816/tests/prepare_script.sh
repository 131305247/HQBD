#!/bin/bash
set -euxo pipefail

cd /home/ibex
git checkout -- .
git clean -fdx
git checkout 70186c57aeff46ff47b80e8f3d6e2c3d849f2e5b
git submodule sync --recursive
git submodule update --init --recursive
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y verilator
echo 'export PATH=/usr/bin:$PATH' > /etc/profile.d/ibex-verilator.sh
. /etc/profile.d/ibex-verilator.sh
git rev-parse HEAD > /tmp/ibex_baseline_commit
