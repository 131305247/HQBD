#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 58a8c27f2b88039d3132f8ac0db4ee346f96b537
git submodule update --init --recursive
