#!/bin/bash
set -euo pipefail

cd /home/ibex

git checkout -f f385d4d6b1d1a2455baf0bec7cc77d3073c37cff
git submodule sync --recursive
git submodule update --init --recursive

mkdir -p /tools/verilator
if [ ! -x /tools/verilator/v4.210/bin/verilator ]; then
  cd /tmp
  curl -L -o verilator-v4.210.tar.gz https://storage.googleapis.com/verilator-builds/verilator-v4.210.tar.gz
  tar -C /tools/verilator -xzf verilator-v4.210.tar.gz
  cd /home/ibex
fi

export PATH="/tools/verilator/v4.210/bin:/opt/micromamba/envs/ibex/bin:$PATH"
python3 -m pip uninstall -y fusesoc edalize >/dev/null 2>&1 || true
python3 -m pip install --no-input \
  git+https://github.com/lowRISC/edalize.git@ot \
  git+https://github.com/lowRISC/fusesoc.git@ot \
  mako

cat >/etc/profile.d/ibex-path.sh <<'EOF'
export PATH="/tools/verilator/v4.210/bin:/opt/micromamba/envs/ibex/bin:$PATH"
EOF
chmod +x /etc/profile.d/ibex-path.sh
. /etc/profile.d/ibex-path.sh

git rev-parse HEAD >/tmp/ibex_baseline_commit
