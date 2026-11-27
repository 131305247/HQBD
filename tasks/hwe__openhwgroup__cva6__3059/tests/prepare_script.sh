#!/bin/bash
set -euo pipefail

export NUM_JOBS="${NUM_JOBS:-4}"

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/cva6
git reset --hard
git clean -fdx
git checkout 79701408ff41d1e3f207bc2c05643eba5132dcbc
git submodule sync --recursive
git submodule update --init --recursive

# Stage 2: keep the Python environment compatible with repo helper scripts
python -m pip install -U pip PyYAML bitstring

# Stage 3: install a prebuilt RISC-V toolchain
toolchain_dir="/tools/riscv"
toolchain_url="${CVA6_RISCV_TOOLCHAIN_URL:-https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases/download/v14.2.0-3/xpack-riscv-none-elf-gcc-14.2.0-3-linux-x64.tar.gz}"
if [[ ! -x "$toolchain_dir/bin/riscv-none-elf-gcc" ]]; then
  echo "[INFO] Installing prebuilt RISC-V toolchain from $toolchain_url"
  rm -rf "$toolchain_dir"
  mkdir -p "$toolchain_dir"
  curl -fLs -o /tmp/cva6-riscv-toolchain.tar.gz "$toolchain_url"
  tar -C "$toolchain_dir" -xf /tmp/cva6-riscv-toolchain.tar.gz --strip-components=1
  rm -f /tmp/cva6-riscv-toolchain.tar.gz
else
  echo "[INFO] Reusing existing RISC-V toolchain at $toolchain_dir"
fi

# Stage 4: select repo-required Verilator without installing Spike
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
    version="$(sed -n 's/.*VERILATOR_HASH=\"\([^\"]*\)\".*/\1/p' "$script" | head -n1)"
    if [[ -z "$version" ]]; then
      version="$(sed -n 's@.*verilator-\([0-9][0-9.]*\)\.t.*@\1@p' "$script" | head -n1)"
    fi
  fi
  echo "$version"
}

preinstalled_verilator_dir() {
  case "$1" in
    v5.008|v5.018)
      echo "/tools/verilator-$1"
      ;;
    *)
      return 1
      ;;
  esac
}

build_verilator_on_demand() {
  local script="$1"
  local version="$2"
  local prefix="$3"
  echo "[INFO] Building Verilator via $script into $prefix"
  if [[ "$script" == "verif/regress/install-verilator.sh" ]]; then
    export VERILATOR_INSTALL_DIR="$prefix"
    export VERILATOR_BUILD_DIR="/tmp/verilator-build-${version}"
    bash "$script"
    rm -rf "$VERILATOR_BUILD_DIR"
  else
    mkdir -p /home/cva6/tmp
    export VERILATOR_ROOT="$prefix"
    bash "$script"
    rm -rf /home/cva6/tmp/verilator-*
  fi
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

selected_verilator_dir=""
if selected_verilator_dir="$(preinstalled_verilator_dir "$required_verilator" 2>/dev/null)"; then
  if [[ -x "$selected_verilator_dir/bin/verilator" ]]; then
    echo "[INFO] Reusing preinstalled Verilator $required_verilator from $selected_verilator_dir"
  else
    build_verilator_on_demand "$verilator_script" "$required_verilator" "$selected_verilator_dir"
  fi
else
  selected_verilator_dir="/tools/verilator-$required_verilator"
  if [[ -x "$selected_verilator_dir/bin/verilator" ]]; then
    echo "[INFO] Reusing dynamically installed Verilator from $selected_verilator_dir"
  else
    build_verilator_on_demand "$verilator_script" "$required_verilator" "$selected_verilator_dir"
  fi
fi

ln -sfn "$selected_verilator_dir" /tools/verilator

cat > /etc/cva6_tools_path.sh <<'EOF'
export RISCV=/tools/riscv
export VERILATOR_INSTALL_DIR=/tools/verilator
export VERILATOR_ROOT=/tools/verilator/share/verilator
export VERILATOR_BIN=/tools/verilator/bin/verilator_bin
for d in /tools/verilator/bin /tools/riscv/bin; do
  [ -d "$d" ] && export PATH="$d:$PATH"
done
export C_INCLUDE_PATH="$VERILATOR_ROOT/include:$VERILATOR_ROOT/include/vltstd${C_INCLUDE_PATH:+:$C_INCLUDE_PATH}"
export CPLUS_INCLUDE_PATH="$VERILATOR_ROOT/include:$VERILATOR_ROOT/include/vltstd${CPLUS_INCLUDE_PATH:+:$CPLUS_INCLUDE_PATH}"
EOF

if ! grep -q "/etc/cva6_tools_path.sh" /etc/cva6_bash_env; then
  echo "source /etc/cva6_tools_path.sh" >> /etc/cva6_bash_env
fi
source /etc/cva6_tools_path.sh

echo "[INFO] Verilator ready: $(verilator_bin --version | head -n1)"
echo "[INFO] Toolchain ready: $(riscv-none-elf-gcc --version | head -n1)"
