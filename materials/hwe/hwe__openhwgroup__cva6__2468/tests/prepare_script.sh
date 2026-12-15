#!/bin/bash
set -euo pipefail

export NUM_JOBS="${NUM_JOBS:-4}"

cd /home/cva6
git reset --hard
git clean -fdx
git checkout 53b51ac5a7d9e9a40e1f0f6b98514af50d768999
git submodule sync --recursive
git submodule update --init --recursive

detect_verilator_script() {
  if [[ -f verif/regress/install-verilator.sh ]]; then
    echo "verif/regress/install-verilator.sh"
  elif [[ -f ci/install-verilator.sh ]]; then
    echo "ci/install-verilator.sh"
  fi
}

detect_verilator_version() {
  local script="$1"
  local version=""
  version="$(sed -n 's/.*VERILATOR_HASH="\([^"]*\)".*/\1/p' "$script" | head -n1)"
  if [[ -z "$version" ]]; then
    version="$(sed -n 's@.*verilator-\([0-9][0-9.]*\)\.t.*@\1@p' "$script" | head -n1)"
    if [[ -n "$version" && "$version" != v* ]]; then
      version="v$version"
    fi
  fi
  printf '%s\n' "$version"
}

verilator_script="$(detect_verilator_script)"
if [[ -z "$verilator_script" ]]; then
  echo "[ERROR] Unable to locate the repo Verilator install script"
  exit 1
fi

required_verilator="$(detect_verilator_version "$verilator_script")"
if [[ -z "$required_verilator" ]]; then
  echo "[ERROR] Unable to determine the required Verilator version from $verilator_script"
  exit 1
fi

case "$required_verilator" in
  v5.008|v5.018)
    selected_verilator_dir="/tools/verilator-$required_verilator"
    ;;
  *)
    echo "[ERROR] Required Verilator version $required_verilator is not preinstalled in /tools"
    exit 1
    ;;
esac

if [[ ! -x "$selected_verilator_dir/bin/verilator" ]]; then
  echo "[ERROR] Missing preinstalled Verilator at $selected_verilator_dir"
  exit 1
fi

ln -sfn "$selected_verilator_dir" /tools/verilator

cat > /etc/cva6_tools_path.sh <<'EOF'
export NUM_JOBS="${NUM_JOBS:-4}"
export VERILATOR_INSTALL_DIR="/tools/verilator"
export VERILATOR_ROOT="/tools/verilator"
unset VERILATOR_BIN

if [[ -d "/tools/verilator/bin" ]]; then
  export PATH="/tools/verilator/bin:$PATH"
fi

if [[ -d "/tools/verilator/include" ]]; then
  export C_INCLUDE_PATH="/tools/verilator/include:/tools/verilator/include/vltstd${C_INCLUDE_PATH:+:$C_INCLUDE_PATH}"
  export CPLUS_INCLUDE_PATH="/tools/verilator/include:/tools/verilator/include/vltstd${CPLUS_INCLUDE_PATH:+:$CPLUS_INCLUDE_PATH}"
fi
EOF

if ! grep -q "/etc/cva6_tools_path.sh" /etc/cva6_bash_env; then
  echo "source /etc/cva6_tools_path.sh" >> /etc/cva6_bash_env
fi

source /etc/cva6_tools_path.sh
unset VERILATOR_BIN

echo "[INFO] Selected Verilator script: $verilator_script"
echo "[INFO] Selected Verilator version: $required_verilator"
echo "[INFO] Verilator ready: $(verilator --version | head -n1)"
echo "[INFO] Skipping RISC-V toolchain and Spike installation for module-level Verilator reproduction"
