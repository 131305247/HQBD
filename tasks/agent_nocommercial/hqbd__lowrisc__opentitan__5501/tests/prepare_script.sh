#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 1715552d57f007905965062c21d2a0f2e77db554
git submodule update --init --recursive
