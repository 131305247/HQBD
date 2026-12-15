#!/bin/bash
set -euo pipefail

cd /home/ibex

git fetch --all --tags
git checkout 37fd4236c854fdda4543ce7cdced6d48149e2c3e
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y verilator

cat > /etc/profile.d/ibex-tools.sh <<'EOF'
export PATH=/usr/bin:$PATH
EOF

. /etc/profile.d/ibex-tools.sh
git rev-parse HEAD
