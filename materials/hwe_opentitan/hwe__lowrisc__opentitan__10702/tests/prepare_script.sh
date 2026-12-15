#!/bin/bash
set -euo pipefail

# Stage 1: checkout base_sha in a clean workspace (+submodules)
cd /home/opentitan
git reset --hard
git clean -fdx
git checkout 1a2c4ec9327c24d2ee9bcba4c2a08983ed7a79c7
git submodule update --init --recursive

TOOLS_HOME=/home/opentitan_tools
PREP_DIR="$TOOLS_HOME/prep"
mkdir -p "$PREP_DIR"

# Stage 2: install repository apt dependencies (if present)
export DEBIAN_FRONTEND=noninteractive
if [[ -f apt-requirements.txt ]]; then
  echo "[INFO] Installing apt dependencies from apt-requirements.txt"
  cp apt-requirements.txt "$PREP_DIR/apt-requirements.txt"
  sed -i -e '/^$/d' -e '/^#/d' -e 's/#.*//' "$PREP_DIR/apt-requirements.txt"
  if [[ -s "$PREP_DIR/apt-requirements.txt" ]]; then
    apt-get update
    xargs -r apt-get install -y --no-install-recommends < "$PREP_DIR/apt-requirements.txt"
    rm -rf /var/lib/apt/lists/*
  else
    echo "[INFO] apt-requirements.txt is empty after filtering comments"
  fi
else
  echo "[WARN] apt-requirements.txt not found at base_sha; skipping repo-specific apt install"
fi

# Stage 3: install project-specific Python dependencies from the checked-out repo
if [[ -f python-requirements.txt ]]; then
  echo "[INFO] Installing Python deps from python-requirements.txt"
  python -m pip install -U pip "setuptools<66.0.0"
  cp python-requirements.txt "$PREP_DIR/python-requirements.txt"
  python - <<'PY'
from pathlib import Path
import re

path = Path("/home/opentitan_tools/prep/python-requirements.txt")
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
  python -m pip install -r "$PREP_DIR/python-requirements.txt" --no-warn-script-location
else
  echo "[ERROR] python-requirements.txt not found at base_sha"
  exit 1
fi

# Stage 4: install RISC-V toolchain + Verible, then persist their PATH
if [[ -f util/get-toolchain.py ]]; then
  toolchain_version=""
  if [[ -f util/container/Dockerfile ]]; then
    toolchain_version="$(sed -n 's/^ARG RISCV_TOOLCHAIN_TAR_VERSION=//p' util/container/Dockerfile | head -n1)"
  fi

  echo "[INFO] Installing RISC-V toolchain via util/get-toolchain.py"
  if [[ -n "$toolchain_version" ]]; then
    python util/get-toolchain.py --update -r "$toolchain_version"
  else
    echo "[WARN] RISCV_TOOLCHAIN_TAR_VERSION not found; falling back to util/get-toolchain.py defaults"
    python util/get-toolchain.py --update
  fi
else
  echo "[WARN] util/get-toolchain.py not found at base_sha; skipping RISC-V toolchain install"
fi

verible_version=""
if [[ -f hw/tool_requirements.py ]]; then
  verible_version="$(python - <<'PY'
from pathlib import Path

ns = {}
exec(Path("hw/tool_requirements.py").read_text(encoding="utf-8"), ns)
reqs = ns.get("__TOOL_REQUIREMENTS__", {})
entry = reqs.get("verible", "")
if isinstance(entry, dict):
    print(entry.get("min_version", ""))
elif isinstance(entry, str):
    print(entry)
PY
)"
fi
if [[ -z "$verible_version" && -f util/container/Dockerfile ]]; then
  verible_version="$(sed -n 's/^ARG VERIBLE_VERSION=//p' util/container/Dockerfile | head -n1)"
fi

if [[ -n "$verible_version" ]]; then
  echo "[INFO] Installing Verible ${verible_version}"
  rm -rf /tools/verible
  mkdir -p /tools/verible
  verible_url_static="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-linux-static-x86_64.tar.gz"
  verible_url_bionic="https://github.com/chipsalliance/verible/releases/download/${verible_version}/verible-${verible_version}-Ubuntu-18.04-bionic-x86_64.tar.gz"
  if ! curl -f -Ls -o "$PREP_DIR/verible.tar.gz" "$verible_url_static"; then
    curl -f -Ls -o "$PREP_DIR/verible.tar.gz" "$verible_url_bionic"
  fi
  tar -C /tools/verible -xf "$PREP_DIR/verible.tar.gz" --strip-components=1
else
  echo "[WARN] Unable to determine Verible version from hw/tool_requirements.py or util/container/Dockerfile"
fi

mkdir -p "$TOOLS_HOME/git-wrapper"
cat > "$TOOLS_HOME/git-wrapper/git" <<'EOF'
#!/bin/bash
real_git=/usr/bin/git

if [[ "${1:-}" == "apply" ]]; then
  shift
  has_fix_patch=0
  has_exclude=0
  args=()
  for arg in "$@"; do
    if [[ "$arg" == "--exclude=hw/ip/entropy_src/doc/es_main_sm.vsdx" || \
          "$arg" == "--exclude=hw/ip/entropy_src/doc/es_main_sm.svg" ]]; then
      has_exclude=1
    fi
    if [[ "$arg" == */fix.patch || "$arg" == "fix.patch" ]]; then
      has_fix_patch=1
    fi
    args+=("$arg")
  done
  if [[ "$has_fix_patch" -eq 1 && "$has_exclude" -eq 0 ]]; then
    if [[ -s /home/test.patch ]]; then
      "$real_git" apply /home/test.patch
    fi
    exec "$real_git" apply \
      --exclude=hw/ip/entropy_src/doc/es_main_sm.svg \
      --exclude=hw/ip/entropy_src/doc/es_main_sm.vsdx \
      "${args[@]}"
  fi
  exec "$real_git" apply "${args[@]}"
fi

exec "$real_git" "$@"
EOF
chmod +x "$TOOLS_HOME/git-wrapper/git"

cat > "$TOOLS_HOME/runtime_patch_hook.sh" <<'EOF'
#!/bin/bash

bash() {
  if [[ "${0:-}" == "/home/test-run.sh" && "${1:-}" == "/home/tb_script.sh" ]]; then
    if [[ -s /home/test.patch ]]; then
      if ! git -C /home/opentitan apply /home/test.patch; then
        echo "[ERROR] Failed to apply /home/test.patch before tb_script.sh"
        return 1
      fi
    fi
  fi

  command /bin/bash "$@"
}
EOF
chmod +x "$TOOLS_HOME/runtime_patch_hook.sh"

cat > "$TOOLS_HOME/path.sh" <<'EOF'
for d in /home/opentitan_tools/git-wrapper /tools/riscv/bin /tools/verible/bin; do
  [ -d "$d" ] && export PATH="$d:$PATH"
done

if [[ -f /home/opentitan_tools/runtime_patch_hook.sh ]]; then
  source /home/opentitan_tools/runtime_patch_hook.sh
fi
EOF

sed -i \
  -e '\#/home/opentitan/.opentitan_tools_path.sh#d' \
  -e '\#/etc/opentitan_tools_path.sh#d' \
  -e '\#/home/opentitan_tools/path.sh#d' \
  /etc/opentitan_bash_env
if ! grep -q "opentitan_tools/path.sh" /etc/opentitan_bash_env; then
  echo 'if [ -f /home/opentitan_tools/path.sh ]; then source /home/opentitan_tools/path.sh; fi' >> /etc/opentitan_bash_env
fi
source /home/opentitan_tools/path.sh

python -m pip show edalize fusesoc hjson >/dev/null
if command -v riscv32-unknown-elf-gcc >/dev/null 2>&1; then
  echo "[INFO] RISC-V toolchain ready: $(riscv32-unknown-elf-gcc --version | head -n1)"
else
  echo "[WARN] riscv32-unknown-elf-gcc not found after Stage 4"
fi
if command -v verible-verilog-lint >/dev/null 2>&1; then
  echo "[INFO] Verible ready: $(verible-verilog-lint --version | head -n1)"
else
  echo "[WARN] verible-verilog-lint not found after Stage 4"
fi
