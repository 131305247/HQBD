#!/bin/bash
set -euo pipefail

cd /home/ibex

git checkout -f 23806e2ad7d0d6fab429ae227d9a45cbd42f0fb3
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y \
  git \
  make \
  gcc \
  g++ \
  pkg-config \
  libelf-dev \
  srecord \
  python3-pip \
  python3-setuptools \
  python3-wheel \
  python3-yaml \
  python3-dev \
  flex \
  bison \
  device-tree-compiler \
  verilator \
  gcc-riscv64-unknown-elf \
  binutils-riscv64-unknown-elf

python3 -m pip install --upgrade pip setuptools wheel
python3 -m pip install -r python-requirements.txt

cat > /etc/profile.d/ibex-path.sh <<'EOF'
export PATH=/opt/micromamba/envs/ibex/bin:$PATH
EOF
chmod 0644 /etc/profile.d/ibex-path.sh
export PATH=/opt/micromamba/envs/ibex/bin:$PATH

git rev-parse HEAD | tee /tmp/ibex_baseline_commit.txt
