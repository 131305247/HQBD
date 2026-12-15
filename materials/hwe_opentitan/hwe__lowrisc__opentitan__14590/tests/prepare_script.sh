#!/bin/bash
set -euo pipefail

cd /home/opentitan

git checkout --force 4ae68f9bbdc2616b0ab5084b680440ee13c1f08b
git submodule sync --recursive
git submodule update --init --recursive

if [ -f apt-requirements.txt ]; then
  mapfile -t pkgs < <(sed -e '/^\s*#/d' -e '/^\s*$/d' -e 's/#.*//' apt-requirements.txt)
  if [ "${#pkgs[@]}" -gt 0 ]; then
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y "${pkgs[@]}"
  fi
fi

FILTERED_REQ="/home/opentitan/.tb_prepare_python_requirements.txt"
PY_GE_37="$(python3 - <<'PY'
import sys
print(1 if sys.version_info >= (3, 7) else 0)
PY
)"

awk -v py_ge_37="$PY_GE_37" '
  /^types-pkg_resources$/ { next }
  py_ge_37 && /^types-dataclasses$/ { next }
  { print }
' python-requirements.txt > "$FILTERED_REQ"

python3 -m pip install "setuptools<81"
python3 -m pip install -r "$FILTERED_REQ"

RISCV_VERSION="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n 1)"
VERIBLE_VERSION="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n 1)"

python3 util/get-toolchain.py -r "$RISCV_VERSION"

rm -rf /tools/verible
mkdir -p /tools/verible
curl -f -Ls -o /home/opentitan/.tb_verible.tar.gz \
  "https://github.com/chipsalliance/verible/releases/download/${VERIBLE_VERSION}/verible-${VERIBLE_VERSION}-Ubuntu-18.04-bionic-x86_64.tar.gz"
tar -C /tools/verible -xf /home/opentitan/.tb_verible.tar.gz --strip-components=1

cat > /home/opentitan/.tb_tool_env.sh <<'EOF'
export PATH=/tools/riscv/bin:/tools/verible/bin:$PATH
EOF

# shellcheck disable=SC1091
source /home/opentitan/.tb_tool_env.sh
