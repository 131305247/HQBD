#!/bin/bash
set -euo pipefail

cd /home/ibex

git fetch --all --tags
git checkout 36db1041605c4e0c62e5e0612f35331647674ed8
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y verilator make g++

cat > /home/ibex/.pr282_env.sh <<'EOF'
export PATH=/usr/bin:$PATH
EOF

. /home/ibex/.pr282_env.sh
