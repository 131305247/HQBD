#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout c36f247fc9e1a72eb9210b7d3b492c6d9ad9063e
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  echo "[INFO] Installing apt dependencies from apt-requirements.txt"
  cp apt-requirements.txt /tmp/opentitan-apt-requirements.txt
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' /tmp/opentitan-apt-requirements.txt
  if [[ -s /tmp/opentitan-apt-requirements.txt ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < /tmp/opentitan-apt-requirements.txt
    rm -rf /var/lib/apt/lists/*
  fi
  rm -f /tmp/opentitan-apt-requirements.txt
fi

python -m pip install -U pip "setuptools<66.0.0"
python -m pip install \
  hjson \
  mako \
  pyyaml \
  anytree \
  gitpython \
  tabulate \
  "ipyxact>=0.2.4" \
  git+https://github.com/lowRISC/edalize.git@ot \
  git+https://github.com/lowRISC/fusesoc.git@ot \
  --no-warn-script-location
python -m pip show edalize fusesoc hjson >/dev/null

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
  rm -rf /tools/verible
  mkdir -p /tools/verible
  curl -f -Ls -o /tmp/verible.tar.gz \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
  tar -C /tools/verible -xf /tmp/verible.tar.gz --strip-components=1
  rm -f /tmp/verible.tar.gz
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
source /etc/opentitan_tools_path.sh || true

echo "[INFO] fusesoc ready: $(command -v fusesoc)"
if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
  echo "[INFO] RISC-V toolchain ready: $(riscv32-unknown-elf-gcc --version | head -n1)"
fi
