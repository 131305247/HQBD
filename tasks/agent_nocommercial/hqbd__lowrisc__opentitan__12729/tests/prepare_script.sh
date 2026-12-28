#!/bin/bash
set -euo pipefail

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout ac635cc09becb1d184b34541d712f3e38de129f8
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
PREP_TMP="/home/opentitan/.prep_tmp"
rm -rf "${PREP_TMP}"
mkdir -p "${PREP_TMP}"

# Stage 2: install repository apt dependencies
if [[ -f apt-requirements.txt ]]; then
  echo "[INFO] Installing apt dependencies from apt-requirements.txt"
  sed -e '/^$/d' -e '/^#/d' -e 's/#.*//' apt-requirements.txt > "${PREP_TMP}/apt-requirements.txt"
  if [[ -s "${PREP_TMP}/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "${PREP_TMP}/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  else
    echo "[INFO] apt-requirements.txt is empty after filtering comments"
  fi
else
  echo "[WARN] apt-requirements.txt not found at base_sha; skipping repo-specific apt install"
fi

# Stage 3: install Python dependencies
if [[ -f python-requirements.txt ]]; then
  echo "[INFO] Installing Python deps from python-requirements.txt"
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt "${PREP_TMP}/python-requirements.txt"
  python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prep_tmp/python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {"types-dataclasses", "types-pkg_resources"}:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  python -m pip install -r "${PREP_TMP}/python-requirements.txt" --no-warn-script-location
else
  echo "[ERROR] python-requirements.txt not found at base_sha"
  exit 1
fi

# Stage 4: install the toolchain and Verible, then persist their PATH
if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=""
  if [[ -f util/container/Dockerfile ]]; then
    toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
  fi
  echo "[INFO] Installing RISC-V toolchain via util/get-toolchain.py"
  if [[ -n "${toolchain_version}" ]]; then
    python util/get-toolchain.py --update -r "${toolchain_version}"
  else
    python util/get-toolchain.py --update
  fi
else
  echo "[WARN] util/get-toolchain.py not found at base_sha; skipping RISC-V toolchain install"
fi

verible_version=""
if [[ -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -n "${verible_version}" ]]; then
  verible_asset="verible-${verible_version}-linux-static-x86_64.tar.gz"
  if grep -q 'Ubuntu-18.04-bionic' util/container/Dockerfile; then
    verible_asset="verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz"
  fi
  echo "[INFO] Installing Verible ${verible_version}"
  rm -rf /tools/verible
  mkdir -p /tools/verible
  curl -f -Ls -o "${PREP_TMP}/verible.tar.gz" \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/${verible_asset}"
  tar -C /tools/verible -xf "${PREP_TMP}/verible.tar.gz" --strip-components=1
else
  echo "[WARN] Unable to determine Verible version from util/container/Dockerfile"
fi

cat > /etc/opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  [ -d "$d" ] && export PATH="$d:$PATH"
done
EOF

if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /etc/opentitan_tools_path.sh

python -m pip show edalize fusesoc hjson >/dev/null
if ! command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
  echo "[ERROR] riscv32-unknown-elf-gcc not found after toolchain install"
  exit 1
fi
if ! command -v verible-verilog-lint >/dev/null 2>&1; then
  echo "[ERROR] verible-verilog-lint not found after Verible install"
  exit 1
fi

echo "[INFO] RISC-V toolchain ready: $(riscv32-unknown-elf-gcc --version | head -n1)"
echo "[INFO] Verible ready: $(verible-verilog-lint --version | head -n1)"

rm -rf "${PREP_TMP}"
