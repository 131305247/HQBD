#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 05af19dc74e8a84750638d0ba71ffffaaa94c936
git submodule update --init --recursive
