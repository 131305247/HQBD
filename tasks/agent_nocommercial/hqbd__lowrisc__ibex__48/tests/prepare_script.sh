#!/bin/bash
set -euxo pipefail

cd /home/ibex

git checkout 145269fdc88e1d545fca692fd3e3a43c99e1ac12
git submodule update --init --recursive

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y verilator

echo 'export PATH=/usr/bin:$PATH' >> /root/.bashrc
export PATH="/usr/bin:$PATH"

git rev-parse HEAD > /tmp/ibex_baseline_commit
