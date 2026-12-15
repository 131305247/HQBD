#!/bin/bash
set -euo pipefail

cd /home/opentitan

git checkout -f fe55a04a75a8f6dea914a6c6188615e11e4fb138
git submodule sync --recursive
git submodule update --init --recursive

if [ -f apt-requirements.txt ]; then
  mapfile -t apt_pkgs < <(grep -vE '^\s*#|^\s*$' apt-requirements.txt)
  if [ "${#apt_pkgs[@]}" -gt 0 ]; then
    apt-get update
    apt-get install -y "${apt_pkgs[@]}"
  fi
fi

python3 -m pip install "setuptools<81"

if [ -f python-requirements.txt ]; then
  sed \
    -e 's#git+https://github.com/olofk/ipyxact.git@master#git+https://github.com/olofk/ipyxact.git@main#' \
    python-requirements.txt >/tmp/python-requirements.mswebench.txt
  python3 -m pip install -r /tmp/python-requirements.mswebench.txt
  python3 -m pip install "setuptools<81"
fi

toolchain_ver="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
if [ -n "${toolchain_ver}" ]; then
  python3 util/get-toolchain.py -u -f -r "${toolchain_ver}"
fi

mkdir -p /tools/verible/bin
cat >/etc/profile.d/10-opentitan-path.sh <<'EOF'
export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH
EOF

export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH
