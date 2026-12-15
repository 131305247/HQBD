#!/bin/bash
set -euo pipefail

cd /home/ibex
git reset --hard
git clean -fdx
git checkout 2ce6653c65dad0987ff56631694f4f814a14a2b6
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends verilator
rm -rf /var/lib/apt/lists/*

cat > /etc/ibex_tools_path.sh <<'EOF'
export PATH=/usr/bin:$PATH
EOF

if [[ ! -f /etc/ibex_bash_env ]]; then
  touch /etc/ibex_bash_env
fi

if ! grep -q "/etc/ibex_tools_path.sh" /etc/ibex_bash_env; then
  echo "source /etc/ibex_tools_path.sh" >> /etc/ibex_bash_env
fi

source /etc/ibex_tools_path.sh

BASE_FILE="/home/ibex_base_commit.txt"
git rev-parse HEAD > "$BASE_FILE"
echo "[INFO] Baseline HEAD recorded to $BASE_FILE: $(cat "$BASE_FILE")"
