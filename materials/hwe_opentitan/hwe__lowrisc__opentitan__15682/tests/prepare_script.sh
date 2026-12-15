#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 4ad3f30781a95dff7e161bc0ed865e3972b2446b
git submodule update --init --recursive

if ! command -v vcs >/dev/null 2>&1; then
  echo "[ERROR] vcs not found in base image"
  exit 1
fi
