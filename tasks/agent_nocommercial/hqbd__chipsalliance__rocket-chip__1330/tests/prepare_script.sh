#!/bin/bash
set -euo pipefail

cd /home/rocket-chip

git checkout -f 8f3009feb1cc5f0242d17822f4578e1a5f8c3e57

tool_dir=/home/rocket-chip/.hqbd_tools/iverilog
tool_root="$tool_dir/root"
bin_dir="$tool_root/usr/bin"
lib_dir="$tool_root/usr/lib/x86_64-linux-gnu/ivl"
compat_dir="$tool_root/usr/x86_64-linux-gnu/ivl"
deb_path="$tool_dir/iverilog.deb"
deb_url="http://archive.ubuntu.com/ubuntu/pool/universe/i/iverilog/iverilog_11.0-1.1_amd64.deb"

mkdir -p "$tool_dir"

if [[ ! -x "$bin_dir/iverilog" || ! -x "$bin_dir/vvp" ]]; then
  rm -rf "$tool_root"
  if command -v wget >/dev/null 2>&1; then
    wget -q -O "$deb_path" "$deb_url"
  else
    curl -fsSL -o "$deb_path" "$deb_url"
  fi
  dpkg-deb -x "$deb_path" "$tool_root"
fi

if [[ -d "$lib_dir" && ! -e "$compat_dir" ]]; then
  mkdir -p "$(dirname "$compat_dir")"
  ln -s ../lib/x86_64-linux-gnu/ivl "$compat_dir"
fi

"$bin_dir/iverilog" -V > "$tool_dir/version.txt"
