#!/bin/bash
set -euo pipefail

export DEBIAN_FRONTEND=noninteractive

cd /home/ibex

git fetch --all --tags --quiet || true
git checkout -f 396d6fa68ad08bb10d46e4ce971bd8575605c67f
git submodule update --init --recursive

apt-get update
apt-get install -y --no-install-recommends \
  ca-certificates \
  git \
  g++ \
  make \
  verilator

cat >/etc/profile.d/ibex_tb_env.sh <<'EOF'
export PATH="/usr/bin:/bin:$PATH"
EOF

# shellcheck disable=SC1091
. /etc/profile.d/ibex_tb_env.sh
