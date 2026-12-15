#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout f1fa7c1e92ca71b3c4b473317bfc14f8deb93bf2
git submodule update --init --recursive
