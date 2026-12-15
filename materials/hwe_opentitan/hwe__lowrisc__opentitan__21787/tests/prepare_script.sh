#!/bin/bash
set -e

cd /home/opentitan

BASE_SHA=8d74044ba8dff650aced48b31a112b90160ced97
PREP_DIR=/home/opentitan/.prepare

# Stage 1: checkout base_sha in a clean workspace (+submodules)
git reset --hard
git clean -fdx
git checkout "$BASE_SHA"
git submodule update --init --recursive

rm -rf "$PREP_DIR"
mkdir -p "$PREP_DIR"

# Stage 2: install repository apt dependencies
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt "$PREP_DIR/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "$PREP_DIR/apt-requirements.txt"
  if [[ -s "$PREP_DIR/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "$PREP_DIR/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  fi
fi

# Stage 3: install project-specific Python dependencies
python -m pip install -U pip "setuptools<66.0.0"
cp python-requirements.txt "$PREP_DIR/python-requirements.txt"
python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prepare/python-requirements.txt")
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

# Stage 4: install toolchain + verible and persist PATH
if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=$(python - <<'PY'
from pathlib import Path
import re

text = Path("util/container/Dockerfile").read_text(encoding="utf-8")
match = re.search(r"ARG RISCV_TOOLCHAIN_TAR_VERSION=([^\s]+)", text)
print(match.group(1) if match else "")
PY
)
  if [[ -n "$toolchain_version" ]]; then
    python util/get-toolchain.py --update -r "$toolchain_version"
  else
    python util/get-toolchain.py --update
  fi
fi

verible_version=$(python - <<'PY'
from pathlib import Path
import re

text = Path("util/container/Dockerfile").read_text(encoding="utf-8")
match = re.search(r"ARG VERIBLE_VERSION=([^\s]+)", text)
print(match.group(1) if match else "")
PY
)

if [[ -n "$verible_version" ]]; then
  verible_tar="$PREP_DIR/verible.tar.gz"
  mkdir -p /tools/verible
  curl -f -L \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-20.04-focal-x86_64.tar.gz" \
    -o "$verible_tar"
  rm -rf /tools/verible/*
  tar -xzf "$verible_tar" -C /tools/verible --strip-components=1
fi

cat > /etc/opentitan_tools_path.sh <<'EOF'
export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH
EOF

if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi

source /etc/opentitan_tools_path.sh
