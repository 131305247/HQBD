#!/bin/bash
set -euo pipefail

cd /home/ibex

git fetch --all --tags --quiet
git checkout -f 97fa5cf28024b882ffa1acbe81f6b6c865715840
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
if ! command -v verilator >/dev/null 2>&1 || ! command -v pip3 >/dev/null 2>&1 || \
   ! command -v make >/dev/null 2>&1 || ! command -v g++ >/dev/null 2>&1; then
  apt-get update
  apt-get install -y verilator python3-pip make g++
fi

export PATH="/usr/local/bin:/opt/micromamba/envs/ibex/bin:${PATH}"

if ! command -v fusesoc >/dev/null 2>&1 || ! python3 - <<'PY'
import importlib.util
mods = ("mako", "edalize", "anytree")
missing = [m for m in mods if importlib.util.find_spec(m) is None]
raise SystemExit(0 if not missing else 1)
PY
then
  python3 -m pip install --no-input \
    git+https://github.com/lowRISC/edalize.git@ot \
    git+https://github.com/lowRISC/fusesoc.git@ot \
    mako \
    anytree
fi

cat > /etc/profile.d/ibex_path.sh <<'EOF'
export PATH=/usr/local/bin:/opt/micromamba/envs/ibex/bin:$PATH
EOF

. /etc/profile.d/ibex_path.sh
command -v verilator >/dev/null
command -v fusesoc >/dev/null
