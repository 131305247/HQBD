#!/bin/bash
set -euo pipefail

cd /home/opentitan

# Stage 1: checkout base_sha in a clean workspace and sync submodules.
git reset --hard
git clean -fdx
git checkout e3a148bc38ccf5e555d3644682b714e21d185042
git submodule update --init --recursive

PREP_ROOT="/home/opentitan/.prepare"
TOOLS_ROOT="/home/opentitan_tools"
mkdir -p "${PREP_ROOT}" "${TOOLS_ROOT}"

# Stage 2: install repository apt dependencies.
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  echo "[INFO] Installing apt dependencies from apt-requirements.txt"
  cp apt-requirements.txt "${PREP_ROOT}/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "${PREP_ROOT}/apt-requirements.txt"
  if [[ -s "${PREP_ROOT}/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "${PREP_ROOT}/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  else
    echo "[INFO] apt-requirements.txt is empty after filtering comments"
  fi
else
  echo "[WARN] apt-requirements.txt not found at base_sha"
fi

# Stage 3: install Python dependencies from the checked-out repo.
if [[ -f python-requirements.txt ]]; then
  echo "[INFO] Installing Python deps from python-requirements.txt"
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt "${PREP_ROOT}/python-requirements.txt"
  grep -v -E '^(types-dataclasses|types-pkg_resources)$' \
    "${PREP_ROOT}/python-requirements.txt" \
    | sed -E 's/(#egg=[A-Za-z0-9_.-]+)[[:space:]]+[<>=!~].*/\1/' \
    > "${PREP_ROOT}/python-requirements.fixed.txt"
  mv "${PREP_ROOT}/python-requirements.fixed.txt" "${PREP_ROOT}/python-requirements.txt"
  python -m pip install -r "${PREP_ROOT}/python-requirements.txt" --no-warn-script-location
else
  echo "[ERROR] python-requirements.txt not found at base_sha"
  exit 1
fi

# Stage 4: install the toolchain and Verible outside the repo so runtime git clean does not remove them.
toolchain_version=""
if [[ -f util/container/Dockerfile ]]; then
  toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
fi
if [[ -n "${toolchain_version}" ]]; then
  echo "[INFO] Installing RISC-V toolchain ${toolchain_version}"
  python util/get-toolchain.py --update --install-dir "${TOOLS_ROOT}/riscv" -r "${toolchain_version}"
else
  echo "[WARN] RISCV_TOOLCHAIN_TAR_VERSION not found; falling back to util/get-toolchain.py defaults"
  python util/get-toolchain.py --update --install-dir "${TOOLS_ROOT}/riscv"
fi

verible_version=""
if [[ -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi
verible_url=""
if [[ -n "${verible_version}" ]]; then
  verible_url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
fi

# Older OpenTitan commits can point at Verible releases that are no longer hosted.
if [[ -z "${verible_url}" ]] || ! curl -IfLs "${verible_url}" >/dev/null; then
  verible_version="v0.0-4053-g89d4d98a"
  verible_url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
fi

echo "[INFO] Installing Verible ${verible_version}"
rm -rf "${TOOLS_ROOT}/verible"
mkdir -p "${TOOLS_ROOT}/verible"
curl -f -Ls -o "${PREP_ROOT}/verible.tar.gz" "${verible_url}"
tar -C "${TOOLS_ROOT}/verible" -xf "${PREP_ROOT}/verible.tar.gz" --strip-components=1
rm -f "${PREP_ROOT}/verible.tar.gz"

cat > /home/opentitan/.hqbd_tools_env.sh <<'EOF'
export PATH="/home/opentitan_tools/riscv/bin:/home/opentitan_tools/verible/bin:$PATH"
EOF

export PATH="/home/opentitan_tools/riscv/bin:/home/opentitan_tools/verible/bin:$PATH"
python -m pip show edalize fusesoc hjson >/dev/null
echo "[INFO] RISC-V toolchain ready: $(riscv32-unknown-elf-gcc --version | head -n1)"
echo "[INFO] Verible ready: $(verible-verilog-lint --version | head -n1)"
