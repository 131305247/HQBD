#!/bin/bash
set -euo pipefail

cd /home/ibex
git checkout -f 59254498489d441f64c24e6b344fce73d0d8bbce
git clean -fdx
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  ca-certificates \
  git \
  make \
  g++ \
  flex \
  bison \
  perl \
  python3 \
  wget \
  xz-utils \
  zlib1g-dev \
  libfl-dev \
  verilator

cat > /etc/profile.d/ibex-verilator-path.sh <<'EOF'
export PATH="/usr/bin:$PATH"
EOF

export PATH="/usr/bin:$PATH"
git rev-parse HEAD > /home/ibex/.baseline_commit
