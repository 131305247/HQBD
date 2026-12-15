#!/bin/bash
set -euo pipefail

cd /home/opentitan

git fetch --all
git checkout df237121377d48a1fc44d02fbd5e828660bd293e
git submodule update --init --recursive

if [ -f apt-requirements.txt ]; then
  export DEBIAN_FRONTEND=noninteractive
  apt-get update
  pkgs=$(sed -e 's/#.*//' -e '/^\s*$/d' apt-requirements.txt | tr '\n' ' ')
  if [ -n "$pkgs" ]; then
    apt-get install -y --no-install-recommends $pkgs
  fi
  rm -rf /var/lib/apt/lists/*
fi

tmp_req=/tmp/python-requirements-fixed.txt
python - <<'PY'
from pathlib import Path

src = Path("python-requirements.txt").read_text().splitlines()
out = []
for line in src:
    if "git+https://github.com/lowRISC/fusesoc.git@ot#egg=fusesoc" in line:
        out.append("git+https://github.com/lowRISC/fusesoc.git@ot#egg=fusesoc")
    elif "git+https://github.com/lowRISC/edalize.git@ot#egg=edalize" in line:
        out.append("git+https://github.com/lowRISC/edalize.git@ot#egg=edalize")
    else:
        out.append(line)

Path("/tmp/python-requirements-fixed.txt").write_text("\n".join(out) + "\n")
PY

python -m pip install -r "$tmp_req"
python -m pip install "setuptools<81" "premailer<3.10"

toolchain_version=$(python - <<'PY'
from pathlib import Path
import re

text = Path("util/container/Dockerfile").read_text()
match = re.search(r"ARG RISCV_TOOLCHAIN_TAR_VERSION=([^\s]+)", text)
print(match.group(1) if match else "latest")
PY
)
./util/get-toolchain.py -r "$toolchain_version"

verible_version=$(python - <<'PY'
from pathlib import Path
import re

text = Path("util/container/Dockerfile").read_text()
match = re.search(r"ARG VERIBLE_VERSION=([^\s]+)", text)
print(match.group(1) if match else "v0.0-3622-g07b310a3")
PY
)

if [ ! -x /tools/verible/bin/verible-verilog-syntax ]; then
  tarball="/tmp/verible-${verible_version}-linux-static-x86_64.tar.gz"
  curl -L --fail -o "$tarball" \
    "https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
  rm -rf /tools/verible
  mkdir -p /tools/verible
  tar -xzf "$tarball" -C /tools/verible --strip-components=1
  rm -f "$tarball"
fi

if ! grep -q '/tools/riscv/bin:/tools/verible/bin' /etc/opentitan_bash_env; then
  printf 'export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH\n' >> /etc/opentitan_bash_env
fi
