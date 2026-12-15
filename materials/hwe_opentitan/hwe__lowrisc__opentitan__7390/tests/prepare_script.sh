#!/bin/bash
set -euo pipefail

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 6dcff4827283b5999727729f4f63272acd0a56dc
git submodule update --init --recursive

# Stage 2: install repository apt dependencies (if present)
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  echo "[INFO] Installing apt dependencies from apt-requirements.txt"
  cp apt-requirements.txt /tmp/opentitan-apt-requirements.txt
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' /tmp/opentitan-apt-requirements.txt
  if [[ -s /tmp/opentitan-apt-requirements.txt ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < /tmp/opentitan-apt-requirements.txt
    rm -rf /var/lib/apt/lists/*
  else
    echo "[INFO] apt-requirements.txt is empty after filtering comments"
  fi
  rm -f /tmp/opentitan-apt-requirements.txt
else
  echo "[WARN] apt-requirements.txt not found at base_sha; skipping repo-specific apt install"
fi

# Stage 3: this reproducer is VCS-only and does not require Python tooling
echo "[INFO] Skipping Python dependency installation for this VCS-only reproducer"

# Stage 4: this reproducer does not require the RISC-V toolchain or Verible
echo "[INFO] Skipping toolchain and Verible installation for this VCS-only reproducer"
