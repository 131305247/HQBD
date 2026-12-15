#!/bin/bash
set -euo pipefail

cd /home/opentitan

git checkout -f d361da6a10ba99cf7c67798f362d324b1ef0885f
git submodule sync --recursive
git submodule update --init --recursive

export PATH="/tools/riscv/bin:/tools/verible/bin:${PATH}"
if [ -n "${BASH_ENV:-}" ]; then
  if ! grep -q '/tools/riscv/bin:/tools/verible/bin' "${BASH_ENV}"; then
    echo 'export PATH="/tools/riscv/bin:/tools/verible/bin:${PATH}"' >> "${BASH_ENV}"
  fi
fi
