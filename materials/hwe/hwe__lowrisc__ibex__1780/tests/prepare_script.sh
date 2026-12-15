#!/bin/bash

set -euo pipefail

cd /home/ibex

git checkout 1affeff5278d5b2d84984cd3bf173f72d9f024da
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive

apt-get update
apt-get install -y \
  verilator \
  libelf-dev \
  zlib1g-dev \
  python3-dev \
  python3-pip \
  python3-setuptools \
  python3-wheel \
  python3-yaml \
  make \
  g++ \
  gcc \
  flex \
  bison \
  git \
  curl \
  wget \
  ca-certificates

python3 -m pip install -U pip 'setuptools<66.0.0' wheel
python3 -m pip install \
  'git+https://github.com/lowRISC/edalize.git@ot' \
  'git+https://github.com/lowRISC/fusesoc.git@ot' \
  pyyaml \
  mako \
  junit-xml \
  pathlib3x \
  typing-utils \
  gitpython \
  typeguard \
  portalocker \
  hjson \
  'mistletoe>=0.7.2' \
  'premailer<3.9.0'

cat > /etc/profile.d/ibex-tools.sh <<'EOF'
export PATH=/opt/micromamba/envs/ibex/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
EOF

source /etc/profile.d/ibex-tools.sh

git rev-parse HEAD > /tmp/ibex_baseline_commit
