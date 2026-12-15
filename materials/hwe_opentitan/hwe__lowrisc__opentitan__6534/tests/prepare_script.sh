#!/bin/bash
set -e

# Check out the baseline in a clean workspace.
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 9e8c3c8ceadf6fc573e9c1b776eac77b5a69d686
git submodule update --init --recursive

# Install the repository Python dependencies needed by FuseSoC and primgen.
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

python -m pip show fusesoc edalize hjson mako >/dev/null
