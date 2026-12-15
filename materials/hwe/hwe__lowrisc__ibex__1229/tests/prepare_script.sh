#!/bin/bash
set -euxo pipefail

export PATH="/opt/micromamba/envs/ibex/bin:/opt/micromamba/condabin:$PATH"

cd /home/ibex
git fetch --all --tags
git checkout a4238bdd8d505344b7b6f9a4ff41197e3e8aebe4
git reset --hard a4238bdd8d505344b7b6f9a4ff41197e3e8aebe4
git clean -fdx
git submodule update --init --recursive

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y \
  python3-pip \
  python3-setuptools \
  python3-wheel \
  python3-yaml \
  make \
  g++ \
  flex \
  bison \
  libelf-dev \
  zlib1g-dev \
  git \
  xz-utils

python3 -m pip install --upgrade pip setuptools wheel
python3 -m pip install \
  git+https://github.com/lowRISC/edalize.git@ot \
  git+https://github.com/lowRISC/fusesoc.git@ot \
  pyyaml \
  mako

micromamba install -n ibex -y -c conda-forge verilator=4.228 elfutils zlib

printf '%s\n' 'export PATH="/opt/micromamba/envs/ibex/bin:/opt/micromamba/condabin:$PATH"' >/etc/profile.d/ibex-path.sh
chmod 644 /etc/profile.d/ibex-path.sh
export PATH="/opt/micromamba/envs/ibex/bin:/opt/micromamba/condabin:$PATH"

git rev-parse HEAD >/tmp/ibex_baseline_commit
