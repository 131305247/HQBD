#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 9dc9aa2d19985c03a72764dd4d75d0c5ee90fda2
git submodule update --init --recursive
