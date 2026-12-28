#!/bin/bash
set -euo pipefail

export NUM_JOBS="${NUM_JOBS:-4}"

cd /home/rocket-chip

git checkout -f 8bcff9eb86fb10833b4de42d778a65f9f85fceef
git submodule sync --recursive || true
git submodule update --init chisel3 firrtl hardfloat

FESVR_DIR=/home/rocket-chip/.deps/riscv-fesvr
FESVR_COMMIT=21e48156e8dc2d0ac53bee50c72b022f95529651

mkdir -p /home/rocket-chip/.deps
if [ ! -d "${FESVR_DIR}/.git" ]; then
  git init "${FESVR_DIR}"
  git -C "${FESVR_DIR}" remote add origin https://github.com/riscv/riscv-fesvr.git
fi

git -C "${FESVR_DIR}" fetch --depth 1 origin "${FESVR_COMMIT}"
git -C "${FESVR_DIR}" checkout -f FETCH_HEAD

if ! grep -q 'stdexcept' "${FESVR_DIR}/fesvr/dtm.cc"; then
  sed -i '2i #include <stdexcept>' "${FESVR_DIR}/fesvr/dtm.cc"
fi

mkdir -p "${FESVR_DIR}/build"
cd "${FESVR_DIR}/build"
../configure --prefix=/home/rocket-chip/.hqbd-tools/fesvr --target=riscv64-unknown-elf
make -j"${NUM_JOBS}" libfesvr.so
