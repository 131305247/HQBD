#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 011a9ea8b7468e8565a239f47ba61f30a849fea8
git submodule update --init --recursive
