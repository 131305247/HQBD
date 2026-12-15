#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 14a880bfd98c94baa311c2e33da3327392bb3eee
git submodule update --init --recursive
