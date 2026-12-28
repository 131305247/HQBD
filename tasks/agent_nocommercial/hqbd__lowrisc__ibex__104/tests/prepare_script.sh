#!/bin/bash
set -euo pipefail

cd /home/ibex
git fetch --all --tags
git switch --detach d00db652277ba9d33a8ac68794b5260c6ed168d9
git submodule update --init --recursive || true

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y verilator

cat >/etc/profile.d/ibex-path.sh <<'EOF'
export PATH=/usr/bin:$PATH
EOF

. /etc/profile.d/ibex-path.sh
