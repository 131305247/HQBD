#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 2e6283bb516005525ac09a6938a214dd895082e7
git submodule update --init --recursive
