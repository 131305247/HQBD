#!/bin/bash
set -euo pipefail

cd /home/ibex
git checkout -f 892ad8a6213057e20e43f44a2eb70b02d90cce35
git clean -fdx
git submodule update --init --recursive

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y g++ make verilator

cat > /etc/profile.d/ibex_tbgen_env.sh <<'EOF'
export PATH=/usr/bin:$PATH
EOF

. /etc/profile.d/ibex_tbgen_env.sh
git rev-parse HEAD > /tmp/ibex_baseline_commit
