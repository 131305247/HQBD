#!/bin/bash
set -euo pipefail

cd /home/opentitan

git checkout 72cbf34381e856a4deb04a57e35bdc4b9f3e368a
git submodule sync --recursive
git submodule update --init --recursive

python3 -m pip install --user mako hjson semantic_version tabulate pyyaml --no-warn-script-location
