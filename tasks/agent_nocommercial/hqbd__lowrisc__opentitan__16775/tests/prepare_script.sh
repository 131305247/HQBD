#!/bin/bash
set -e

# Stage 1: checkout the requested baseline and sync submodules.
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout c2d5fa865b035da4a660b1e4770eaa76e0495c79
git submodule update --init --recursive

PREP_DIR="/home/opentitan/.prep"
rm -rf "$PREP_DIR"
mkdir -p "$PREP_DIR"

# Stage 2: install repository apt dependencies.
export DEBIAN_FRONTEND=noninteractive
if [[ -f /home/opentitan/apt-requirements.txt ]]; then
  cp /home/opentitan/apt-requirements.txt "$PREP_DIR/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "$PREP_DIR/apt-requirements.txt"
  if [[ -s "$PREP_DIR/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "$PREP_DIR/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  fi
fi

# Stage 3: install Python dependencies from the checked-out repo.
if [[ ! -f /home/opentitan/python-requirements.txt ]]; then
  echo "[ERROR] python-requirements.txt not found"
  exit 1
fi

python -m pip install -U pip "setuptools<66.0.0"
cp /home/opentitan/python-requirements.txt "$PREP_DIR/python-requirements.txt"
python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prep/python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {"types-dataclasses", "types-pkg_resources"}:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
python -m pip install -r "$PREP_DIR/python-requirements.txt" --no-warn-script-location

# Stage 4: install the RISC-V toolchain and Verible versions required by this commit.
toolchain_version=""
verible_version=""
verible_archive_suffix="linux-static-x86_64.tar.gz"
if [[ -f /home/opentitan/util/container/Dockerfile ]]; then
  toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' /home/opentitan/util/container/Dockerfile | head -n1)"
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' /home/opentitan/util/container/Dockerfile | head -n1)"
  if grep -q 'Ubuntu-18.04-bionic-x86_64.tar.gz' /home/opentitan/util/container/Dockerfile; then
    verible_archive_suffix="Ubuntu-18.04-bionic-x86_64.tar.gz"
  fi
fi

if [[ -f /home/opentitan/util/get-toolchain.py ]]; then
  if [[ -n "$toolchain_version" ]]; then
    python /home/opentitan/util/get-toolchain.py --update -r "$toolchain_version"
  else
    python /home/opentitan/util/get-toolchain.py --update
  fi
fi

if [[ -z "$verible_version" && -f /home/opentitan/hw/tool_requirements.py ]]; then
  verible_version="$(python - <<'PY'
from pathlib import Path

ns = {}
exec(Path("/home/opentitan/hw/tool_requirements.py").read_text(encoding="utf-8"), ns)
reqs = ns.get("__TOOL_REQUIREMENTS__", {})
entry = reqs.get("verible", "")
if isinstance(entry, dict):
    print(entry.get("min_version", ""))
elif isinstance(entry, str):
    print(entry)
PY
)"
fi

if [[ -n "$verible_version" ]]; then
  rm -rf /tools/verible
  mkdir -p /tools/verible
  curl -f -Ls -o "$PREP_DIR/verible.tar.gz" \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-${verible_archive_suffix}"
  tar -C /tools/verible -xf "$PREP_DIR/verible.tar.gz" --strip-components=1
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
riscv32-unknown-elf-gcc --version | head -n1
verible-verilog-lint --version | head -n1

rm -rf "$PREP_DIR"
