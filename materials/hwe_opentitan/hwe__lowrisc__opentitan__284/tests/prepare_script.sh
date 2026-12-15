#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 467389de7f50fd690fbb0b88600ae9149648c40f
git submodule update --init --recursive
