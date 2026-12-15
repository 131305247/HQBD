#!/bin/bash
set -euo pipefail

export NUM_JOBS="${NUM_JOBS:-4}"

cd /home/cva6
git reset --hard
git clean -fdx
git checkout a5e1e76a549272979bb98b5ae1978a7f378e3017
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
  if [[ -n "$script" ]]; then
    version="$(sed -n 's/.*VERILATOR_HASH="\([^"]*\)".*/\1/p' "$script" | head -n1)"
  fi
  echo "$version"
}

build_verilator_on_demand() {
  local script="$1"
  local version="$2"
  local prefix="$3"

  export VERILATOR_INSTALL_DIR="$prefix"
  export VERILATOR_BUILD_DIR="/tmp/verilator-build-${version}"
  bash "$script"
  rm -rf "$VERILATOR_BUILD_DIR"

  if [[ -d "$prefix/share/verilator/include" ]]; then
    ln -sfn "$prefix/share/verilator/include" "$prefix/include"
  fi
}

verilator_script="$(detect_verilator_script)"
required_verilator="$(detect_verilator_version "$verilator_script")"

if [[ -z "$verilator_script" || -z "$required_verilator" ]]; then
  echo "[ERROR] Unable to determine required Verilator version"
  exit 1
fi

selected_verilator_dir="/tools/verilator-${required_verilator}"
if [[ ! -x "$selected_verilator_dir/bin/verilator" ]]; then
  build_verilator_on_demand "$verilator_script" "$required_verilator" "$selected_verilator_dir"
fi

ln -sfn "$selected_verilator_dir" /tools/verilator

cat > /etc/cva6_tools_path.sh <<'EOF'
export NUM_JOBS="${NUM_JOBS:-4}"
if [[ -d /tools/verilator/bin ]]; then
  export PATH="/tools/verilator/bin:$PATH"
fi
if [[ -d /tools/verilator/share/verilator/include ]]; then
  export C_INCLUDE_PATH="/tools/verilator/share/verilator/include:/tools/verilator/share/verilator/include/vltstd${C_INCLUDE_PATH:+:$C_INCLUDE_PATH}"
  export CPLUS_INCLUDE_PATH="/tools/verilator/share/verilator/include:/tools/verilator/share/verilator/include/vltstd${CPLUS_INCLUDE_PATH:+:$CPLUS_INCLUDE_PATH}"
fi
EOF

if [[ -f /etc/cva6_bash_env ]] && ! grep -q "/etc/cva6_tools_path.sh" /etc/cva6_bash_env; then
  echo "source /etc/cva6_tools_path.sh" >> /etc/cva6_bash_env
fi

source /etc/cva6_tools_path.sh
unset VERILATOR_ROOT VERILATOR_BIN VERILATOR_INSTALL_DIR
echo "[INFO] Verilator ready: $(/tools/verilator/bin/verilator --version | head -n1)"
echo "[INFO] Python deps: not-required"
echo "[INFO] RISC-V toolchain: not-required"
echo "[INFO] Spike: not-required"
