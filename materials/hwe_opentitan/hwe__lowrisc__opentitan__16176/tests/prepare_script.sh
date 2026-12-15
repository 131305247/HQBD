#!/bin/bash
set -euo pipefail

cd /home/opentitan

git fetch --all --tags --prune
git checkout e9b6c6c01ee0acdffe69d4204449a6cac2ba6bbd
git submodule sync --recursive
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
if [ -f apt-requirements.txt ]; then
  packages=$(sed -e '/^$/d' -e '/^#/d' -e 's/#.*//' apt-requirements.txt)
  if [ -n "${packages}" ]; then
    apt-get install -y ${packages}
  fi
fi

python3 -m pip install -r python-requirements.txt --no-warn-script-location
python3 -m pip install "setuptools<81" --no-warn-script-location

if [ ! -d /tools/riscv/bin ]; then
  ./util/get-toolchain.py -r 20220210-1
fi

if [ ! -x /tools/verible/bin/verible-verilog-syntax ]; then
  tmpdir=$(mktemp -d)
  curl -f -Ls -o "${tmpdir}/verible.tar.gz" \
    https://github.com/chipsalliance/verible/releases/download/v0.0-2135-gb534c1fe/verible-v0.0-2135-gb534c1fe-Ubuntu-18.04-bionic-x86_64.tar.gz
  mkdir -p /tools/verible
  tar -C /tools/verible -xf "${tmpdir}/verible.tar.gz" --strip-components=1
  rm -rf "${tmpdir}"
fi

if ! grep -q '/tools/riscv/bin:/tools/verible/bin' /etc/opentitan_bash_env; then
  printf '\nexport PATH=/tools/riscv/bin:/tools/verible/bin:$PATH\n' >> /etc/opentitan_bash_env
fi
