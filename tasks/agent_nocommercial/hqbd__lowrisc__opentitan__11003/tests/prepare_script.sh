#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout b3a4b12f1ca121ea996dad9b2f3683c10731b442
git submodule update --init --recursive
