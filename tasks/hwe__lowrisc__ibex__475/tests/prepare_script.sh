#!/bin/bash
set -euo pipefail

cd /home/ibex

git config --global --add safe.directory /home/ibex
git checkout -f aefbcdceb327a7af47e8c9af710a5110aab5a0eb
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
if ! command -v verilator >/dev/null 2>&1; then
  apt-get update
  apt-get install -y verilator
fi

grep -qxF 'export PATH=/usr/bin:$PATH' /root/.bashrc || echo 'export PATH=/usr/bin:$PATH' >> /root/.bashrc
export PATH=/usr/bin:$PATH

git rev-parse HEAD > /tmp/ibex_base_commit.txt
echo "BASELINE_COMMIT=$(cat /tmp/ibex_base_commit.txt)"
