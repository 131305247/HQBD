#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout d88e2dd0bcff264e3c7c42f2939efcb62d15577b
git submodule update --init --recursive

# Stage 2: install repository apt dependencies (if present)
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  echo "[INFO] Installing apt dependencies from apt-requirements.txt"
  cp apt-requirements.txt /tmp/opentitan-apt-requirements.txt
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' /tmp/opentitan-apt-requirements.txt
  if [[ -s /tmp/opentitan-apt-requirements.txt ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < /tmp/opentitan-apt-requirements.txt
    rm -rf /var/lib/apt/lists/*
  else
    echo "[INFO] apt-requirements.txt is empty after filtering comments"
  fi
  rm -f /tmp/opentitan-apt-requirements.txt
else
  echo "[WARN] apt-requirements.txt not found at d88e2dd0bcff264e3c7c42f2939efcb62d15577b; skipping repo-specific apt install"
fi

# Stage 3: install project-specific Python dependencies from the checked-out repo
if [[ -f python-requirements.txt ]]; then
  echo "[INFO] Installing Python deps from python-requirements.txt"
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
else
  echo "[ERROR] python-requirements.txt not found at d88e2dd0bcff264e3c7c42f2939efcb62d15577b"
  exit 1
fi

# Stage 4: install RISC-V toolchain + Verible, then persist their PATH
if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=""
  if [[ -f util/container/Dockerfile ]]; then
    toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
  fi

  echo "[INFO] Installing RISC-V toolchain via util/get-toolchain.py"
  if [[ -n "$toolchain_version" ]]; then
    python util/get-toolchain.py --update -r "$toolchain_version"
  else
    echo "[WARN] RISCV_TOOLCHAIN_TAR_VERSION not found; falling back to util/get-toolchain.py defaults"
    python util/get-toolchain.py --update
  fi
else
  echo "[WARN] util/get-toolchain.py not found at d88e2dd0bcff264e3c7c42f2939efcb62d15577b; skipping RISC-V toolchain install"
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
  echo "[INFO] Installing Verible ${verible_version}"
  rm -rf /tools/verible
  mkdir -p /tools/verible

  verible_url="$(python - "$verible_version" <<'PY'
import json
import sys
import urllib.request

version = sys.argv[1]
tags = [version]
if version.startswith("v"):
    tags.append(version[1:])

for tag in tags:
    try:
        with urllib.request.urlopen(
            f"https://api.github.com/repos/chipsalliance/verible/releases/tags/{tag}"
        ) as resp:
            release = json.load(resp)
    except Exception:
        continue

    for asset in release.get("assets", []):
        name = asset.get("name", "")
        url = asset.get("browser_download_url", "")
        if "linux" in name.lower() and "x86_64" in name and name.endswith(".tar.gz"):
            print(url)
            raise SystemExit(0)

print("")
PY
)"

  if [[ -n "$verible_url" ]]; then
    if curl -f -Ls -o /tmp/verible.tar.gz "$verible_url"; then
      if tar -C /tools/verible -xf /tmp/verible.tar.gz --strip-components=1; then
        echo "[INFO] Verible installed from ${verible_url}"
      else
        echo "[WARN] Failed to unpack Verible archive from ${verible_url}; continuing without Verible"
        rm -rf /tools/verible
      fi
      rm -f /tmp/verible.tar.gz
    else
      echo "[WARN] Failed to download Verible from ${verible_url}; continuing without Verible"
      rm -rf /tools/verible
    fi
  else
    echo "[WARN] Unable to find a downloadable Verible asset for ${verible_version}; continuing without Verible"
    rm -rf /tools/verible
  fi
else
  echo "[WARN] Unable to determine Verible version from hw/tool_requirements.py or util/container/Dockerfile"
fi

cat > /etc/opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  [ -d "$d" ] && export PATH="$d:$PATH"
done
true
EOF

if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /etc/opentitan_tools_path.sh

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
