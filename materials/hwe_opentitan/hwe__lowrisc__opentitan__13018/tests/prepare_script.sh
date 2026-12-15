#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout c941279301af2774f8d64120e31466a55669ed25
git submodule update --init --recursive
