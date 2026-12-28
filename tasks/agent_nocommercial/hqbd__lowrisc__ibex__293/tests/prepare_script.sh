#!/bin/bash
set -euxo pipefail

cd /home/ibex

git checkout ac22439374a0bafd6fc2f9d38aefc02e44fa2abb
git submodule update --init --recursive

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y verilator build-essential

echo 'export PATH=/usr/bin:$PATH' >/etc/profile.d/mswebench_ibex_path.sh
chmod 0644 /etc/profile.d/mswebench_ibex_path.sh
export PATH=/usr/bin:$PATH

git rev-parse HEAD >/tmp/mswebench_ibex_baseline_commit
