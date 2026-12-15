#!/bin/bash
set -euo pipefail

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 3eaebb67af70c14885e7e8990a39605a4b42da4b
git submodule update --init --recursive
