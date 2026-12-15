#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 54c37c472b9b9b57558ec53ef87319278c175b75
git submodule update --init --recursive
