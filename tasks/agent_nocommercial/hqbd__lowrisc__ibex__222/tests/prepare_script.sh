#!/bin/bash
set -euo pipefail

BASE_SHA="e5bdf1ea9fd522bb345db6f7310b2c0f9253c706"

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

cd /home/ibex

git checkout "${BASE_SHA}"
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
${SUDO} apt-get update
${SUDO} apt-get install -y verilator make g++

cat <<'EOF' | ${SUDO} tee /etc/profile.d/ibex_tb_tools.sh >/dev/null
export PATH=/usr/bin:$PATH
EOF

export PATH=/usr/bin:$PATH

git rev-parse HEAD > /home/ibex/.tb_baseline_commit
