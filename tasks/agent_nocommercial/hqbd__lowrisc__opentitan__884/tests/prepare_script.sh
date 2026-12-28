#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 42765f88a7ba6ae6b7578906e098c40baed26ea8
git submodule update --init --recursive
