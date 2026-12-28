#!/bin/bash
set -euo pipefail

export NUM_JOBS="${NUM_JOBS:-4}"

cd /home/cva6
git reset --hard
git clean -fdx
git checkout 90d780eb14bb99624ad9a377b5140f1781647a33
git submodule sync --recursive
git submodule update --init --recursive

if [[ -f /home/cva6/verif/regress/install-verilator.sh ]]; then
  verilator_script="/home/cva6/verif/regress/install-verilator.sh"
elif [[ -f /home/cva6/ci/install-verilator.sh ]]; then
  verilator_script="/home/cva6/ci/install-verilator.sh"
else
  echo "[ERROR] Unable to locate install-verilator.sh"
  exit 1
fi

required_verilator="$(sed -n 's/.*VERILATOR_HASH=\"\([^\"]*\)\".*/\1/p' "$verilator_script" | head -n1)"
if [[ -z "$required_verilator" ]]; then
  echo "[ERROR] Unable to detect required Verilator version"
  exit 1
fi

preinstalled_verilator="/tools/verilator-${required_verilator}"
if [[ ! -x "${preinstalled_verilator}/bin/verilator" ]]; then
  echo "[ERROR] Required preinstalled Verilator not found at ${preinstalled_verilator}"
  exit 1
fi

mkdir -p /home/cva6/.hqbd_tools
ln -sfn "${preinstalled_verilator}" /home/cva6/.hqbd_tools/verilator

echo "[INFO] Prepared commit: $(git rev-parse HEAD)"
echo "[INFO] Using Verilator: ${required_verilator}"
echo "[INFO] Verilator symlink: /home/cva6/.hqbd_tools/verilator"
