#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout e2dc6dd5630c0ad189ff5b469272a2a86b088c26
git submodule update --init --recursive

# Stage 2: install repository apt dependencies (if present)
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt /tmp/opentitan-apt-requirements.txt
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' /tmp/opentitan-apt-requirements.txt
  if [[ -s /tmp/opentitan-apt-requirements.txt ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < /tmp/opentitan-apt-requirements.txt
    rm -rf /var/lib/apt/lists/*
  fi
  rm -f /tmp/opentitan-apt-requirements.txt
fi

# Stage 3: install project-specific Python dependencies from the checked-out repo
if [[ ! -f python-requirements.txt ]]; then
  echo "[ERROR] python-requirements.txt not found at base_sha"
  exit 1
fi

python -m pip install -U pip "setuptools<66.0.0"
cp python-requirements.txt /tmp/opentitan-python-requirements.txt
python - <<'PY'
from pathlib import Path
import re

path = Path("/tmp/opentitan-python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {
        "types-dataclasses",
        "types-pkg_resources",
    }:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
python -m pip install -r /tmp/opentitan-python-requirements.txt --no-warn-script-location
rm -f /tmp/opentitan-python-requirements.txt

# Stage 4: install RISC-V toolchain + Verible, then persist their PATH
toolchain_version=""
if [[ -f util/container/Dockerfile ]]; then
  toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -f util/get-toolchain.py ]]; then
  if [[ -n "$toolchain_version" ]]; then
    python util/get-toolchain.py --update -r "$toolchain_version"
  else
    python util/get-toolchain.py --update
  fi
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
if [[ -z "$verible_version" && -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -n "$verible_version" ]]; then
  rm -rf /tools/verible
  mkdir -p /tools/verible
  verible_url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
  if ! curl -f -Ls -o /tmp/verible.tar.gz "$verible_url"; then
    verible_url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz"
    curl -f -Ls -o /tmp/verible.tar.gz "$verible_url"
  fi
  tar -C /tools/verible -xf /tmp/verible.tar.gz --strip-components=1
  rm -f /tmp/verible.tar.gz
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

python - <<'PY'
import edalize
import fusesoc
import hjson

print("python deps ready")
PY

if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
  riscv32-unknown-elf-gcc --version | head -n1
fi
if command -v verible-verilog-lint >/dev/null 2>&1; then
  verible-verilog-lint --version | head -n1
fi
