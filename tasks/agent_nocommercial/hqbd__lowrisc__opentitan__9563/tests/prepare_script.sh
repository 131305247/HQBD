#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout ace7b66e360af35fdd652c554e6e233f9672e104
git submodule update --init --recursive
