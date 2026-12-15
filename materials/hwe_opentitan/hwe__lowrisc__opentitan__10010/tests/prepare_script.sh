#!/bin/bash
set -e

# Minimal prepare flow for this case: the runtime test only needs the checked-out
# baseline tree and initialized submodules. The framework will append its own
# canonical finalize stage after this script.
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout c759af5274d11276c006d661ce14fb99d0e7774b
git submodule update --init --recursive
