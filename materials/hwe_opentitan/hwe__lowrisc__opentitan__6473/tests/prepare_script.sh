#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout ca950b43a0e9ef5013b8e2e5de765bc34fb59b74
git submodule update --init --recursive
