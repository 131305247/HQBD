#!/bin/bash
set -euo pipefail

cd /home/opentitan

TMP_DIR=/home/opentitan/.tb_prepare
rm -rf "$TMP_DIR"
mkdir -p "$TMP_DIR"

# Stage 1: checkout base SHA and submodules.
git reset --hard
git clean -fdx
git checkout 780788efc8dc7669dbc7314a6026f8bacbc46f7e
git submodule update --init --recursive
mkdir -p "$TMP_DIR"

# Stage 2: install repository apt dependencies.
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt "$TMP_DIR/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "$TMP_DIR/apt-requirements.txt"
  if [[ -s "$TMP_DIR/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "$TMP_DIR/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  fi
fi

# Stage 3: install Python dependencies from the checked-out tree.
python -m pip install -U pip "setuptools<66.0.0"
cp python-requirements.txt "$TMP_DIR/python-requirements.txt"
python - <<'EOF'
from pathlib import Path
import re

path = Path("/home/opentitan/.tb_prepare/python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {"types-dataclasses", "types-pkg_resources"}:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
EOF
python -m pip install -r "$TMP_DIR/python-requirements.txt" --no-warn-script-location

# Stage 4: install the toolchain and Verible, then persist PATH.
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
  verible_version="$(python - <<'EOF'
from pathlib import Path

ns = {}
exec(Path("hw/tool_requirements.py").read_text(encoding="utf-8"), ns)
reqs = ns.get("__TOOL_REQUIREMENTS__", {})
entry = reqs.get("verible", "")
if isinstance(entry, dict):
    print(entry.get("min_version", ""))
elif isinstance(entry, str):
    print(entry)
EOF
)"
fi
if [[ -z "$verible_version" && -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -n "$verible_version" ]]; then
  rm -rf /tools/verible
  mkdir -p /tools/verible

  verible_downloaded=0
  for suffix in \
    "linux-static-x86_64.tar.gz" \
    "Ubuntu-18.04-bionic-x86_64.tar.gz"; do
    url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-${suffix}"
    if curl -f -Ls -o "$TMP_DIR/verible.tar.gz" "$url"; then
      verible_downloaded=1
      break
    fi
  done

  if [[ $verible_downloaded -ne 1 ]]; then
    echo "[ERROR] Failed to download Verible ${verible_version}" >&2
    exit 1
  fi

  tar -C /tools/verible -xf "$TMP_DIR/verible.tar.gz" --strip-components=1
fi

cat > /etc/opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  [[ -d "$d" ]] && export PATH="$d:$PATH"
done
EOF

if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /etc/opentitan_tools_path.sh

python -m pip show edalize fusesoc hjson >/dev/null
riscv32-unknown-elf-gcc --version | head -n1
verible-verilog-lint --version | head -n1
