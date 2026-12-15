#!/bin/bash
set -euxo pipefail

cd /home/ibex
git fetch --all --tags
git checkout 7728b7b6f2318fb4078945570a55af31ee77537a
git submodule sync --recursive
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y verilator make g++

cat > /etc/profile.d/ibex_tbgen_env.sh <<'EOF'
export PATH=/usr/bin:$PATH
EOF

. /etc/profile.d/ibex_tbgen_env.sh
git rev-parse HEAD > /tmp/ibex_tbgen_baseline_commit
