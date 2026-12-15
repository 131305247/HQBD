#!/bin/bash
set -e

cd /home/opentitan

PREP_DIR="/home/opentitan/.prep_stage"

# Stage 1: checkout base_sha in a clean workspace (+submodules)
git reset --hard
git clean -fdx
git checkout eac39e6f1ec17b897388cbf48bb6c0235fcee138
git submodule update --init --recursive

rm -rf "${PREP_DIR}"
mkdir -p "${PREP_DIR}"

# Stage 2: install repository apt dependencies (if present)
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt "${PREP_DIR}/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "${PREP_DIR}/apt-requirements.txt"
  if [[ -s "${PREP_DIR}/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "${PREP_DIR}/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  fi
fi

# Stage 3: install project-specific Python dependencies from the checked-out repo
if [[ -f python-requirements.txt ]]; then
  python3 -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt "${PREP_DIR}/python-requirements.txt"
  python3 - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prep_stage/python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {"types-dataclasses", "types-pkg_resources"}:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  python3 -m pip install -r "${PREP_DIR}/python-requirements.txt" --no-warn-script-location
else
  echo "[ERROR] python-requirements.txt not found at base_sha"
  exit 1
fi

# Stage 4: install RISC-V toolchain + Verible, then persist their PATH
if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=""
  if [[ -f util/container/Dockerfile ]]; then
    toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
  fi
  if [[ -n "${toolchain_version}" ]]; then
    python3 util/get-toolchain.py --update -r "${toolchain_version}"
  else
    python3 util/get-toolchain.py --update
  fi
fi

verible_version=""
if [[ -f hw/tool_requirements.py ]]; then
  verible_version="$(python3 - <<'PY'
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
  rm -rf /tools/verible
  mkdir -p /tools/verible
  if curl -f -Ls -o "${PREP_DIR}/verible.tar.gz" \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"; then
    tar -C /tools/verible -xf "${PREP_DIR}/verible.tar.gz" --strip-components=1
  else
    echo "[WARN] Skipping Verible ${verible_version}; release is no longer available and this VCS case does not require verible"
  fi
fi

cat > /etc/opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  if [ -d "$d" ]; then
    export PATH="$d:$PATH"
  fi
done
EOF

if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /etc/opentitan_tools_path.sh

python3 -m pip show edalize fusesoc hjson >/dev/null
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

rm -rf "${PREP_DIR}"
