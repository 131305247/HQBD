#!/bin/bash
set -euxo pipefail

cd /home/ibex
git reset --hard
git clean -fdx
git checkout d5ee96fff670cfaf15b9d77a629f9ed450cd8ef3
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y git make g++ perl verilator

cat > /etc/profile.d/ibex_tbgen_path.sh <<'EOF'
export PATH="/usr/bin:$PATH"
EOF

export PATH="/usr/bin:$PATH"

git rev-parse HEAD > /tmp/ibex_baseline_commit
