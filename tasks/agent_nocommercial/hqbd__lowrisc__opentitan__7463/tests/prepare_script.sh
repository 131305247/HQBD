#!/bin/bash
set -e

# Re-enter the micromamba environment provided by the base image.
if [[ -f /etc/opentitan_bash_env ]]; then
  source /etc/opentitan_bash_env
fi

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 211519001d554caeda9ca5dd8e9c084d7a3e6bc5
git submodule update --init --recursive

# Install the repository Python requirements, but skip the default Stage 4 tool
# setup that was breaking the image build.
python -m pip install -U pip "setuptools<66.0.0"
cp python-requirements.txt /tmp/opentitan-python-requirements.txt
python - <<'PY'
from pathlib import Path
import re

path = Path("/tmp/opentitan-python-requirements.txt")
lines = []
for line in path.read_text(encoding="utf-8").splitlines():
    stripped = line.strip()
    if stripped in {
        "types-dataclasses",
        "types-pkg_resources",
    }:
        continue
    line = re.sub(r'(#egg=[A-Za-z0-9_.-]+)\s+[<>=!~].*', r'\1', line)
    lines.append(line)
path.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
python -m pip install -r /tmp/opentitan-python-requirements.txt --no-warn-script-location
rm -f /tmp/opentitan-python-requirements.txt
