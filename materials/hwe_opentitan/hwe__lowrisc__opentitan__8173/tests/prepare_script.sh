#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 36c50ac18eb2fe5513a9bc0ab6946a25e37209c2
git submodule update --init --recursive
