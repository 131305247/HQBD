#!/bin/bash
set -e

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 19a31959ad5e60ad1deaf1cfa5087cc183d24948
git submodule update --init --recursive

# Stage 2: install repository apt dependencies
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  cp apt-requirements.txt /tmp/opentitan-apt-requirements.txt
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' /tmp/opentitan-apt-requirements.txt
  if [[ -s /tmp/opentitan-apt-requirements.txt ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < /tmp/opentitan-apt-requirements.txt
    rm -rf /var/lib/apt/lists/*
  fi
  rm -f /tmp/opentitan-apt-requirements.txt
fi

# Stage 3: install Python dependencies required by dvsim / FuseSoC
python -m pip install -U pip "setuptools<66.0.0"
grep -vE '^(types-dataclasses|types-pkg_resources)$' python-requirements.txt \
  > /tmp/opentitan-python-requirements.txt
python -m pip install -r /tmp/opentitan-python-requirements.txt --no-warn-script-location
rm -f /tmp/opentitan-python-requirements.txt

# Stage 4: this VCS-only flash_ctrl DV flow does not require downloading the
# legacy Verible release encoded in this commit's Dockerfile. Keep optional tool
# directories on PATH if they already exist.
cat > /etc/opentitan_tools_path.sh <<'EOF'
for d in /tools/riscv/bin /tools/verible/bin; do
  if [ -d "$d" ]; then
    export PATH="$d:$PATH"
  fi
done
true
EOF
if ! grep -q "/etc/opentitan_tools_path.sh" /etc/opentitan_bash_env; then
  echo "source /etc/opentitan_tools_path.sh" >> /etc/opentitan_bash_env
fi
source /etc/opentitan_tools_path.sh

python -m pip show edalize fusesoc hjson >/dev/null
