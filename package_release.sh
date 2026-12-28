#!/bin/bash
# Stage a clean, relocatable v0.2.3 release directory.
#
#   ./package_release.sh                 # include heavy workspaces (~4.2 GB)
#   WITH_HEAVY=0 ./package_release.sh    # skip heavy workspaces
#   OUT=/data/releases ./package_release.sh
#
# The result is a directory, not a tarball:
#   tar -C "$OUT" -czf hqbd-v0.2.3.tar.gz hqbd-v0.2.3
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${OUT:-$HERE/dist}"
NAME="hqbd-v0.2.3"
STAGE="$OUT/$NAME"
WITH_HEAVY="${WITH_HEAVY:-1}"

EXCLUDES=(
    --exclude='./logs'
    --exclude='./.venv'
    --exclude='./runs'
    --exclude='./dist'
    --exclude='./__pycache__'
    --exclude='*/__pycache__'
    --exclude='*.pyc'
    --exclude='./config/*.local.yaml'
    --exclude='./configs/*.local.yaml'
    --exclude='./runtime/workspaces/heavy_cache'
)
if [ "$WITH_HEAVY" != "1" ]; then
    EXCLUDES+=(
        --exclude='./runtime/workspaces/heavy_base'
        --exclude='./runtime/workspaces/heavy_base_eda'
        --exclude='./runtime/workspaces/heavy'
    )
fi

rm -rf "$STAGE"
mkdir -p "$STAGE"
tar -C "$HERE" -cf - "${EXCLUDES[@]}" . | tar -C "$STAGE" -xf -

# Fail closed on build-machine paths or leaked credentials.
if grep -rl '/mnt/data' "$STAGE/tasks" "$STAGE/config" \
        "$STAGE/runtime/compose" "$STAGE/runtime/docker" \
        >/dev/null 2>&1; then
    echo "error: release still contains absolute /mnt/data paths" >&2
    exit 1
fi
if [ -e "$STAGE/config/hqbd.local.yaml" ] \
        || [ -e "$STAGE/configs/hqbd.local.yaml" ]; then
    echo "error: local credential config must not be released" >&2
    exit 1
fi
if [ "$WITH_HEAVY" = "1" ]; then
    for name in heavy heavy_base heavy_base_eda; do
        dir="$STAGE/runtime/workspaces/$name"
        if [ ! -d "$dir" ]; then
            echo "error: missing heavy workspace directory: $dir" >&2
            exit 1
        fi
        count=$(find "$dir" -mindepth 1 -maxdepth 1 -type d | wc -l)
        if [ "$count" = "0" ]; then
            echo "error: empty heavy workspace directory: $dir" >&2
            exit 1
        fi
    done
fi

# Every task bundle must have a task.json, and the manifest total must match.
n_tasks=$(find "$STAGE/tasks" -mindepth 3 -maxdepth 3 -name task.json | wc -l)
manifest_total=$(python3 -I -c '
import json, sys
print(json.load(open(sys.argv[1], encoding="utf-8"))["total"])
' "$STAGE/tasks/manifest.json")
if [ "$n_tasks" != "$manifest_total" ]; then
    echo "error: task bundles=$n_tasks but manifest total=$manifest_total" >&2
    exit 1
fi

# License and upstream attribution files must ship with every release.
for file in LICENSE NOTICE THIRD_PARTY_NOTICES/CVDP_LICENSE \
        THIRD_PARTY_NOTICES/CVDP_NOTICE THIRD_PARTY_NOTICES/HWE_LICENSE; do
    if [ ! -s "$STAGE/$file" ]; then
        echo "error: missing required license/notice file $file" >&2
        exit 1
    fi
done

# Full structural/config/trace validation on the staged copy.
if [ "$WITH_HEAVY" = "1" ]; then
    python3 -I "$STAGE/validate_dataset.py"
else
    python3 -I "$STAGE/validate_dataset.py" --allow-missing-heavy
fi

echo "staged: $STAGE"
du -sh "$STAGE"
