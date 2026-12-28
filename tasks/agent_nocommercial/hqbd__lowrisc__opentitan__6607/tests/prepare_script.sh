#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout f69ff773c6d84d7a1febe9619ab17f56af01bfca
git submodule update --init --recursive
