#!/bin/bash
set -euo pipefail

cd /home/opentitan

git checkout c2d5fa865b035da4a660b1e4770eaa76e0495c79
git submodule update --init --recursive

if [ -f apt-requirements.txt ]; then
  sed -e 's/#.*//' -e '/^[[:space:]]*$/d' apt-requirements.txt >/tmp/opentitan-apt-requirements.txt
  if [ -s /tmp/opentitan-apt-requirements.txt ]; then
    apt-get update
    xargs apt-get install -y </tmp/opentitan-apt-requirements.txt
  fi
fi

python3 -m pip install --no-warn-script-location -U pip
python3 -m pip install --no-warn-script-location -r python-requirements.txt
# Old regtool imports pkg_resources, which is removed in newer setuptools releases.
python3 -m pip install --no-warn-script-location "setuptools<81"

if [ ! -x /tools/riscv/bin/riscv32-unknown-elf-gcc ]; then
  python3 util/get-toolchain.py -r 20220210-1
fi

if [ ! -x /tools/verible/bin/verible-verilog-syntax ]; then
  rm -rf /tools/verible
  mkdir -p /tools/verible
  curl -fLs -o /tmp/verible.tar.gz \
    https://github.com/chipsalliance/verible/releases/download/v0.0-2135-gb534c1fe/verible-v0.0-2135-gb534c1fe-Ubuntu-18.04-bionic-x86_64.tar.gz
  tar -C /tools/verible -xf /tmp/verible.tar.gz --strip-components=1
fi

if ! grep -qxF 'export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH' /etc/opentitan_bash_env; then
  echo 'export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH' >> /etc/opentitan_bash_env
fi

export PATH="/tools/riscv/bin:/tools/verible/bin:${PATH}"
