#!/bin/bash
set -e

cd /home/ibex
git reset --hard
git clean -fdx
git checkout c4370083106042cc0398de615e69d661032c04ba
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends verilator
rm -rf /var/lib/apt/lists/*

cat > /etc/ibex_tools_path.sh <<'EOF'
export PATH=/usr/bin:$PATH
EOF

if ! grep -q "/etc/ibex_tools_path.sh" /etc/ibex_bash_env; then
  echo "source /etc/ibex_tools_path.sh" >> /etc/ibex_bash_env
fi

source /etc/ibex_tools_path.sh

git rev-parse HEAD > /home/ibex_base_commit.txt
