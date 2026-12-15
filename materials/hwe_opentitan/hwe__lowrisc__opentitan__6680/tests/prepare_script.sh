#!/bin/bash
set -e

cd /home/opentitan
git reset --hard
git clean -fdx
git checkout fca43823ad5c0c2bb9a96158d85086ab630c819c
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends libncurses5
rm -rf /var/lib/apt/lists/*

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

cat > /etc/opentitan_tools_path.sh <<'EOF'
:
EOF
