#!/bin/bash
set -e

cd /home/opentitan

BASE_SHA="c43e2906516442dec36022f101e109c050d2dd69"
WORK_DIR="/home/opentitan/.prepare_stage"
REQ_APT="${WORK_DIR}/apt-requirements.txt"
REQ_PY="${WORK_DIR}/python-requirements.txt"
VERIBLE_TAR="${WORK_DIR}/verible.tar.gz"
TOOLS_ROOT="/home/opentitan/.tools"
RISCV_DIR="${TOOLS_ROOT}/riscv"
VERIBLE_DIR="${TOOLS_ROOT}/verible"
PATH_SCRIPT="/home/opentitan/.tool_paths.sh"

# Stage 1: checkout base_sha in a clean workspace (+submodules)
git reset --hard
git clean -fdx
git checkout "${BASE_SHA}"
git submodule update --init --recursive

rm -rf "${WORK_DIR}"
mkdir -p "${WORK_DIR}" "${TOOLS_ROOT}"

# Stage 2: install repository apt dependencies
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  echo "[INFO] Installing apt dependencies from apt-requirements.txt"
  cp apt-requirements.txt "${REQ_APT}"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "${REQ_APT}"
  if [[ -s "${REQ_APT}" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "${REQ_APT}"
    rm -rf /var/lib/apt/lists/*
  else
    echo "[INFO] apt-requirements.txt is empty after filtering comments"
  fi
else
  echo "[WARN] apt-requirements.txt not found at ${BASE_SHA}; skipping repo-specific apt install"
fi

# Stage 3: install Python dependencies
if [[ -f python-requirements.txt ]]; then
  echo "[INFO] Installing Python deps from python-requirements.txt"
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt "${REQ_PY}"
  python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prepare_stage/python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {"types-dataclasses", "types-pkg_resources"}:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  python -m pip install -r "${REQ_PY}" --no-warn-script-location
else
  echo "[ERROR] python-requirements.txt not found at ${BASE_SHA}"
  exit 1
fi

# Stage 4: install toolchain and Verible under /home/opentitan
if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=""
  if [[ -f util/container/Dockerfile ]]; then
    toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
  fi
  echo "[INFO] Installing RISC-V toolchain via util/get-toolchain.py"
  if [[ -n "${toolchain_version}" ]]; then
    python util/get-toolchain.py --update --install-dir "${RISCV_DIR}" -r "${toolchain_version}"
  else
    python util/get-toolchain.py --update --install-dir "${RISCV_DIR}"
  fi
else
  echo "[WARN] util/get-toolchain.py not found at ${BASE_SHA}; skipping RISC-V toolchain install"
fi

verible_version=""
if [[ -f hw/tool_requirements.py ]]; then
  verible_version="$(python - <<'PY'
from pathlib import Path

ns = {}
exec(Path("hw/tool_requirements.py").read_text(encoding="utf-8"), ns)
reqs = ns.get("__TOOL_REQUIREMENTS__", {})
entry = reqs.get("verible", "")
if isinstance(entry, dict):
    print(entry.get("min_version", ""))
elif isinstance(entry, str):
    print(entry)
PY
)"
fi
if [[ -z "${verible_version}" && -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -n "${verible_version}" ]]; then
  echo "[INFO] Installing Verible ${verible_version}"
  rm -rf "${VERIBLE_DIR}"
  mkdir -p "${VERIBLE_DIR}"
  curl -f -Ls -o "${VERIBLE_TAR}" \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz"
  tar -C "${VERIBLE_DIR}" -xf "${VERIBLE_TAR}" --strip-components=1
  rm -f "${VERIBLE_TAR}"
else
  echo "[WARN] Unable to determine Verible version from hw/tool_requirements.py or util/container/Dockerfile"
fi

cat > "${PATH_SCRIPT}" <<'EOF'
for d in /home/opentitan/.tools/riscv/bin /home/opentitan/.tools/verible/bin; do
  [ -d "$d" ] && export PATH="$d:$PATH"
done
EOF

source "${PATH_SCRIPT}"

python -m pip show edalize fusesoc hjson >/dev/null
if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
  echo "[INFO] RISC-V toolchain ready: $(riscv32-unknown-elf-gcc --version | head -n1)"
else
  echo "[WARN] riscv32-unknown-elf-gcc not found after Stage 4"
fi
if command -v verible-verilog-lint >/dev/null 2>&1; then
  echo "[INFO] Verible ready: $(verible-verilog-lint --version | head -n1)"
else
  echo "[WARN] verible-verilog-lint not found after Stage 4"
fi
