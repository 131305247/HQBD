#!/bin/bash
set -e

cd /home/ibex

git reset --hard
git clean -fdx
git checkout 1e8381bfa1a1e70056cc25cc1d55c306d1eba680
git submodule update --init --recursive

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y verilator

cat > /etc/profile.d/ibex-tbgen-path.sh <<'EOF'
export PATH="/usr/bin:$PATH"
EOF

export PATH="/usr/bin:$PATH"

git rev-parse HEAD > /tmp/ibex_baseline_commit.txt
