#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 09508586de27b82b2b43b051e5effefeed66d0a4
git submodule update --init --recursive
