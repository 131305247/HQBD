#!/bin/bash
set -euo pipefail

export NOOP_HOME=/home/xiangshan
export XIANGSHAN_HOME=/home/xiangshan

configure_git_urls() {
  git config --global --unset-all url.https://github.com/.insteadOf || true
  git config --global --add url.https://github.com/.insteadOf git://github.com/ || true
  git config --global --add url.https://github.com/.insteadOf git@github.com: || true
  git config --local --unset-all url.https://github.com/.insteadOf || true
  git config --local --add url.https://github.com/.insteadOf git://github.com/ || true
  git config --local --add url.https://github.com/.insteadOf git@github.com: || true
}

repair_torture_env() {
  local path="$1"
  if [[ -d "$path" ]]; then
    git -C "$path" config --local --unset-all url.https://github.com/.insteadOf || true
    git -C "$path" config --local --add url.https://github.com/.insteadOf git://github.com/ || true
    git -C "$path" config --local --add url.https://github.com/.insteadOf git@github.com: || true
    git -C "$path" submodule sync --recursive || true
    git -C "$path" submodule update --init --recursive || true
  fi
}

cd /home/xiangshan

git reset --hard
git clean -fdx
git checkout d97210581eb11c608638db8c84b033f1cda64650

configure_git_urls

git submodule sync --recursive || true
git submodule update --init --recursive || true

repair_torture_env rocket-chip/torture
repair_torture_env huancun/rocket-chip/torture

git submodule update --init --recursive
