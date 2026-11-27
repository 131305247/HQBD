#!/bin/bash
set -euxo pipefail

cd /home/ibex
git fetch origin
git checkout 4a1806f16ffd87bded3201bc923da5317aec8210
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
if ! command -v verilator >/dev/null 2>&1; then
  apt-get update
  apt-get install -y verilator
fi

cat > /home/ibex/.tb_env.sh <<'EOF'
export PATH=/usr/bin:$PATH
EOF

. /home/ibex/.tb_env.sh
