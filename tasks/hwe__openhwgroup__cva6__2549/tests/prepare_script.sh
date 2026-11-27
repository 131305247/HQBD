#!/bin/bash
set -euo pipefail

export NUM_JOBS="${NUM_JOBS:-4}"

cd /home/cva6
git reset --hard
git clean -fdx
git checkout dff627162b4337288cee6821e9138f1d8efc5caf
git submodule sync --recursive
git submodule update --init --recursive

verilator_script=""
if [[ -f verif/regress/install-verilator.sh ]]; then
  verilator_script="verif/regress/install-verilator.sh"
elif [[ -f ci/install-verilator.sh ]]; then
  verilator_script="ci/install-verilator.sh"
fi

if [[ -z "$verilator_script" ]]; then
  echo "[ERROR] Unable to find a Verilator install script for this commit"
  exit 1
fi

required_verilator="$(sed -n 's/.*VERILATOR_HASH=\"\([^\"]*\)\".*/\1/p' "$verilator_script" | head -n1)"
if [[ -z "$required_verilator" ]]; then
  required_verilator="$(sed -n 's@.*verilator-\([0-9][0-9.]*\)\.t.*@\1@p' "$verilator_script" | head -n1)"
fi

if [[ -z "$required_verilator" ]]; then
  echo "[ERROR] Unable to determine the required Verilator version"
  exit 1
fi

selected_verilator_dir="/tools/verilator-${required_verilator}"
if [[ ! -x "$selected_verilator_dir/bin/verilator" ]]; then
  echo "[ERROR] Missing preinstalled Verilator at $selected_verilator_dir"
  exit 1
fi

ln -sfn "$selected_verilator_dir" /tools/verilator

cat > /home/cva6/.cva6_tools_env.sh <<'EOF'
export NUM_JOBS="${NUM_JOBS:-4}"
export VERILATOR_INSTALL_DIR=/tools/verilator
export VERILATOR_ROOT=/tools/verilator
export PATH="/tools/verilator/bin:${PATH}"
if [[ -d /tools/verilator/include ]]; then
  export C_INCLUDE_PATH="/tools/verilator/include:/tools/verilator/include/vltstd${C_INCLUDE_PATH:+:$C_INCLUDE_PATH}"
  export CPLUS_INCLUDE_PATH="/tools/verilator/include:/tools/verilator/include/vltstd${CPLUS_INCLUDE_PATH:+:$CPLUS_INCLUDE_PATH}"
fi
EOF

source /home/cva6/.cva6_tools_env.sh

echo "[INFO] Prepared CVA6 workspace at $(git rev-parse HEAD)"
echo "[INFO] Using Verilator script: $verilator_script"
echo "[INFO] Using Verilator version: $required_verilator"
echo "[INFO] Verilator ready: $(verilator --version | head -n1)"
