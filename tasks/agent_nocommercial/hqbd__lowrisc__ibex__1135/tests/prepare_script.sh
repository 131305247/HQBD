#!/bin/bash
set -euxo pipefail

cd /home/ibex

git reset --hard HEAD
git clean -fdx
git checkout adc574b8b0c10381a7728badc2c67c21daabc63f
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y verilator make g++

cat > /etc/profile.d/pr1135-path.sh <<'EOF'
export PATH="/usr/bin:${PATH}"
EOF
chmod 755 /etc/profile.d/pr1135-path.sh

export PATH="/usr/bin:${PATH}"

git rev-parse HEAD > /tmp/pr1135_baseline_commit
