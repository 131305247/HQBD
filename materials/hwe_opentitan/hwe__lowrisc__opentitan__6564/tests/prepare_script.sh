#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout dd0157d326dba00c8cb8227c643074708c67099a
git submodule update --init --recursive
