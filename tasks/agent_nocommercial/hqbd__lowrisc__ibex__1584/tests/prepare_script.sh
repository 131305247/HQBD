#!/bin/bash
set -euxo pipefail

cd /home/ibex

git checkout 98931c7dff32c3177c8b3ad45e558d4f04320ef2
git submodule update --init --recursive

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y verilator make g++ python3 git

cat > /etc/profile.d/ibex_tbgen_path.sh <<'EOF'
export PATH="/usr/bin:${PATH}"
EOF

. /etc/profile.d/ibex_tbgen_path.sh

git rev-parse HEAD > /tmp/ibex_baseline_commit
