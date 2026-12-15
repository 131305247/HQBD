#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 464cf8b89c41b6a0a6f57f94f151c884c587a2a1
git submodule update --init --recursive

python -m pip install -U pip "setuptools<66.0.0"
python -m pip install --no-warn-script-location \
  "git+https://github.com/lowRISC/fusesoc.git@ot#egg=fusesoc" \
  "git+https://github.com/lowRISC/edalize.git@ot#egg=edalize" \
  hjson \
  mako \
  pyyaml
