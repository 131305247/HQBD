#!/bin/bash
set -euo pipefail

cd /home/ibex

git checkout 94c87ba987f9db6e1cd4dbb3a2605da83bd67ad8
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y \
  curl \
  device-tree-compiler \
  python3 \
  python3-pip \
  python3-setuptools \
  python3-wheel \
  python3-yaml \
  python3-dev \
  srecord \
  zlib1g-dev \
  git \
  make \
  autoconf \
  g++ \
  flex \
  bison \
  libelf-dev \
  clang-format \
  wget \
  xz-utils \
  libcairo2-dev \
  libsystemc \
  libsystemc-dev \
  verilator

python3 -m pip install -U pip "setuptools<66.0.0"
python3 -m pip install -r python-requirements.txt

mkdir -p /home/ibex/.git/.tools/riscv build/toolchain
curl -Ls -o build/toolchain/rv32-toolchain.tar.xz \
  https://github.com/lowRISC/lowrisc-toolchains/releases/download/20200904-1/lowrisc-toolchain-gcc-rv32imcb-20200904-1.tar.xz
tar -C /home/ibex/.git/.tools/riscv -xf build/toolchain/rv32-toolchain.tar.xz --strip-components=1

cat > /home/ibex/.git/.ibex_env.sh <<'EOF'
export PATH=/home/ibex/.git/.tools/riscv/bin:$PATH
EOF

source /home/ibex/.git/.ibex_env.sh
