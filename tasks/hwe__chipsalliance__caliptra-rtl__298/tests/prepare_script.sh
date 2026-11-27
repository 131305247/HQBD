#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace
cd /home/caliptra-rtl
git config core.autocrlf false
git config core.eol lf
git reset --hard
git clean -fdx
git checkout 674ac5f6b6f3000fca2cd87413f9cece08f3c2e2

# Stage 2: sync submodules to the checked-out commit
git submodule sync --recursive || true
git submodule update --init --recursive

# Stage 3: detect tool versions from the checked-out repo and align the environment
verilator_version="v5.044"
riscv_version="v12.1.0"
workflow_file=".github/workflows/build-test-verilator.yml"

if [[ -f "$workflow_file" ]]; then
  detected_verilator="$(awk -F': ' '/^[[:space:]]+VERILATOR_VERSION:/ {gsub(/"/, "", $2); print $2; exit}' "$workflow_file")"
  detected_riscv="$(awk -F': ' '/^[[:space:]]+RISCV_VERSION:/ {gsub(/"/, "", $2); print $2; exit}' "$workflow_file")"
  if [[ -n "$detected_verilator" ]]; then
    verilator_version="$detected_verilator"
  fi
  if [[ -n "$detected_riscv" ]]; then
    riscv_version="$detected_riscv"
  fi
fi

echo "[INFO] Requested Verilator version: ${verilator_version}"
echo "[INFO] Requested RISC-V toolchain version: ${riscv_version}"

if ! command -v verilator >/dev/null 2>&1 || ! verilator --version | head -n1 | grep -q "${verilator_version#v}"; then
  /usr/local/bin/install-verilator-version "${verilator_version}"
fi

if ! command -v riscv64-unknown-elf-gcc >/dev/null 2>&1 || ! riscv64-unknown-elf-gcc --version | head -n1 | grep -q "${riscv_version#v}"; then
  /usr/local/bin/install-caliptra-riscv-toolchain "${riscv_version}"
fi

hash -r

# Stage 4: install minimal Python deps used by the open-source smoke/regression scripts
python -m pip install -U pip setuptools wheel pyyaml
python -m pip show pyyaml >/dev/null

if [[ ! -f tools/scripts/Makefile ]]; then
  echo "[ERROR] tools/scripts/Makefile not found at 674ac5f6b6f3000fca2cd87413f9cece08f3c2e2"
  exit 1
fi

# The verify harness mounts LF-only test/fix patches at runtime. These baseline
# files are CRLF in the upstream tree, so normalize them here and commit the LF
# versions into the synthetic baseline created by stage 5.
for path in \
  src/integration/rtl/caliptra_top.sv \
  src/riscv_core/veer_el2/rtl/dmi/dmi_wrapper.v \
  src/riscv_core/veer_el2/tb/el2_veer_wrapper_tb.sv
do
  perl -0pi -e 's/\r\n/\n/g' "$path"
done

verilator --version | head -n1
riscv64-unknown-elf-gcc --version | head -n1
python --version
