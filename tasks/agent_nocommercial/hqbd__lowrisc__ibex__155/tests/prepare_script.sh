#!/bin/bash
set -euxo pipefail

cd /home/ibex

git checkout a38389e3a2d79e2e067cf40ed308960655f02d2c
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y verilator

cat > /etc/profile.d/tbgen_ibex_path.sh <<'EOF'
export PATH=/usr/bin:$PATH
EOF

export PATH=/usr/bin:$PATH

git rev-parse HEAD >/tmp/tbgen_ibex_baseline_commit
