#!/bin/bash
set -euo pipefail

cd /home/ibex
git fetch origin 6ce8b6ecf2fa931b333c7878bb2345b92f745854
git checkout -f 6ce8b6ecf2fa931b333c7878bb2345b92f745854
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y verilator build-essential git curl ca-certificates

cat >/etc/profile.d/ibex_tbgen_path.sh <<'EOF'
export PATH=/usr/bin:/usr/local/bin:$PATH
EOF

export PATH=/usr/bin:/usr/local/bin:$PATH

git rev-parse HEAD >/tmp/ibex_tbgen_baseline_commit
