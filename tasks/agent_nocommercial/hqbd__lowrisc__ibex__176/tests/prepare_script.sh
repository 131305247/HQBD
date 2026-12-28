#!/bin/bash
set -euo pipefail

cd /home/ibex
git checkout 04f4cd44f6b62a48af65f11143278be00d54132b
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y verilator make g++

cat > /etc/profile.d/ibex-tbgen-path.sh <<'EOF'
export PATH="/usr/bin:${PATH}"
EOF

source /etc/profile.d/ibex-tbgen-path.sh
git rev-parse HEAD > /tmp/ibex_base_commit
