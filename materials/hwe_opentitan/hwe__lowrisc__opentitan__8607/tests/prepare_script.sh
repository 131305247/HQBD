#!/bin/bash
set -e

cd /home/opentitan

BASE_SHA="30390727e5df494c25b86af7fa76a53369ebb547"
WORK_DIR="/home/opentitan/.prepare_pr8607"

git reset --hard
git clean -fdx
git checkout "$BASE_SHA"
git submodule update --init --recursive

rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR"

apt_install_with_retry() {
  local req_file="$1"
  local attempt

  for attempt in 1 2 3; do
    echo "[INFO] apt install attempt ${attempt}"
    rm -rf /var/lib/apt/lists/*
    apt-get update
    if xargs -r apt-get install -y --no-install-recommends < "$req_file"; then
      rm -rf /var/lib/apt/lists/*
      return 0
    fi
    sleep 5
  done

  return 1
}

export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt "$WORK_DIR/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "$WORK_DIR/apt-requirements.txt"
  if [[ -s "$WORK_DIR/apt-requirements.txt" ]]; then
    apt_install_with_retry "$WORK_DIR/apt-requirements.txt"
  else
    echo "[INFO] apt-requirements.txt is empty after filtering comments"
  fi
else
  echo "[WARN] apt-requirements.txt not found at ${BASE_SHA}; skipping repo-specific apt install"
fi

if [[ -f python-requirements.txt ]]; then
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt "$WORK_DIR/python-requirements.txt"
  python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.prepare_pr8607/python-requirements.txt")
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
  python -m pip install -r "$WORK_DIR/python-requirements.txt" --no-warn-script-location
else
  echo "[ERROR] python-requirements.txt not found at ${BASE_SHA}"
  exit 1
fi

if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=""
  if [[ -f util/container/Dockerfile ]]; then
    toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
  fi

  if [[ -n "$toolchain_version" ]]; then
    python util/get-toolchain.py --update -r "$toolchain_version"
  else
    python util/get-toolchain.py --update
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

if [[ -z "$verible_version" && -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -n "$verible_version" ]]; then
  verible_url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
  if ! curl -f -I -L -s -o /dev/null "$verible_url"; then
    latest_verible_url="$(curl -I -L -s -o /dev/null -w '%{url_effective}' \
      https://github.com/chipsalliance/verible/releases/latest)"
    latest_verible_tag="${latest_verible_url##*/}"
    if [[ -n "$latest_verible_tag" ]]; then
      echo "[WARN] Verible ${verible_version} is unavailable; falling back to ${latest_verible_tag}"
      verible_version="$latest_verible_tag"
      verible_url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
    fi
  fi
  rm -rf /tools/verible
  mkdir -p /tools/verible
  curl -f -Ls -o "$WORK_DIR/verible.tar.gz" "$verible_url"
  tar -C /tools/verible -xf "$WORK_DIR/verible.tar.gz" --strip-components=1
  rm -f "$WORK_DIR/verible.tar.gz"
else
  echo "[WARN] Unable to determine Verible version from hw/tool_requirements.py or util/container/Dockerfile"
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
if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
  riscv32-unknown-elf-gcc --version | head -n1
else
  echo "[WARN] riscv32-unknown-elf-gcc not found after Stage 4"
fi
if command -v verible-verilog-lint >/dev/null 2>&1; then
  verible-verilog-lint --version | head -n1
else
  echo "[WARN] verible-verilog-lint not found after Stage 4"
fi

rm -rf "$WORK_DIR"
