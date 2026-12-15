#!/bin/bash
set -euo pipefail

export JAVA_HOME=/opt/jdk8
export PATH="$JAVA_HOME/bin:$PATH"
export RISCV=/tools/riscv
export RISCV_HOME=/tools/riscv

cd /home/rocket-chip

BASE_SHA=ad087dd18d16bd9ae027a1d7f85fe10d09b84821

git checkout -f "$BASE_SHA"

fetch_submodule() {
  local path="$1"
  local slug="$2"
  local sha="$3"

  rm -rf "$path"
  mkdir -p "$path"
  curl -L --fail --retry 5 --retry-delay 2 \
    "https://codeload.github.com/${slug}/tar.gz/${sha}" \
    | tar -xz --strip-components=1 -C "$path"
}

fetch_submodule chisel3 ucb-bar/chisel3 bb12fe7f61d12f51cf5d56b2a66aca0a1234abb3
fetch_submodule firrtl ucb-bar/firrtl cf226360a7681354609779743895d015c3415451
fetch_submodule hardfloat ucb-bar/berkeley-hardfloat dd098501bd6acf074fcd0bb109312adc4d83f9f9

cd /home/rocket-chip/firrtl
java -Dsbt.log.noformat=true -Xmx2G -Xss8M -jar ../sbt-launch.jar publishLocal
