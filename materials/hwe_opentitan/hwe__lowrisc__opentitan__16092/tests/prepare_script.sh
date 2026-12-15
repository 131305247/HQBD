#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 140e189eeb30b0474eb8483a2604b9a8d6f753f2
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt /home/opentitan/.tb_apt_requirements.txt
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' /home/opentitan/.tb_apt_requirements.txt
  if [[ -s /home/opentitan/.tb_apt_requirements.txt ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < /home/opentitan/.tb_apt_requirements.txt
    rm -rf /var/lib/apt/lists/*
  fi
  rm -f /home/opentitan/.tb_apt_requirements.txt
fi

if [[ -f python-requirements.txt ]]; then
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt /home/opentitan/.tb_python_requirements.txt
  python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan/.tb_python_requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {"types-dataclasses", "types-pkg_resources"}:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  python -m pip install -r /home/opentitan/.tb_python_requirements.txt --no-warn-script-location
  rm -f /home/opentitan/.tb_python_requirements.txt
else
  echo "[ERROR] python-requirements.txt not found"
  exit 1
fi

toolchain_version=""
if [[ -f util/container/Dockerfile ]]; then
  toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
fi
if [[ -f util/get-toolchain.py ]]; then
  if [[ -n "${toolchain_version}" ]]; then
    python util/get-toolchain.py --update -r "${toolchain_version}"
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
if [[ -z "${verible_version}" && -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -n "${verible_version}" ]]; then
  default_verible_url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
  legacy_verible_url="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz"
  if curl -f -I -Ls "${default_verible_url}" >/dev/null; then
    verible_url="${default_verible_url}"
  else
    verible_url="${legacy_verible_url}"
  fi
  rm -rf /tools/verible
  mkdir -p /tools/verible
  curl -f -Ls -o /home/opentitan/.tb_verible.tar.gz "${verible_url}"
  tar -C /tools/verible -xf /home/opentitan/.tb_verible.tar.gz --strip-components=1
  rm -f /home/opentitan/.tb_verible.tar.gz
fi

python - <<'PY'
from pathlib import Path

path = Path("/etc/opentitan_bash_env")
lines = [line for line in path.read_text(encoding="utf-8").splitlines()
         if "/home/opentitan/.tb_tools_path.sh" not in line]
block = [
    'for d in /tools/riscv/bin /tools/verible/bin; do',
    '  [ -d "$d" ] && export PATH="$d:$PATH"',
    'done',
]
if not any('for d in /tools/riscv/bin /tools/verible/bin; do' in line for line in lines):
    lines.extend(block)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY

for d in /tools/riscv/bin /tools/verible/bin; do
  [ -d "$d" ] && export PATH="$d:$PATH"
done

python -m pip show edalize fusesoc hjson >/dev/null
riscv32-unknown-elf-gcc --version | head -n1
verible-verilog-lint --version | head -n1
