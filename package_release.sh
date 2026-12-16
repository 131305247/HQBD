#!/bin/bash
# Stage a clean, relocatable v0.2.3 release directory.
#
#   ./package_release.sh                 # include heavy workspaces (~3.5 GB)
#   WITH_HEAVY=0 ./package_release.sh    # skip heavy, ~120 MB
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
    --exclude='./configs/*.local.yaml'
    --exclude='./workspaces/heavy_cache'
)
if [ "$WITH_HEAVY" != "1" ]; then
    EXCLUDES+=(
        --exclude='./workspaces/heavy_base'
        --exclude='./workspaces/heavy_base_eda'
        --exclude='./workspaces/heavy'
    )
fi

rm -rf "$STAGE"
mkdir -p "$STAGE"
tar -C "$HERE" -cf - "${EXCLUDES[@]}" . | tar -C "$STAGE" -xf -

# Fail closed on build-machine paths or leaked credentials.
if grep -rl '/mnt/data' "$STAGE/data" "$STAGE/compose" "$STAGE/materials" \
        >/dev/null 2>&1; then
    echo "error: release still contains absolute /mnt/data paths" >&2
    exit 1
fi
if [ -e "$STAGE/configs/hqbd.local.yaml" ]; then
    echo "error: configs/hqbd.local.yaml must not be released" >&2
    exit 1
fi
if [ "$WITH_HEAVY" = "1" ]; then
    n_compose=$(find "$STAGE/compose/heavy" -name '*.yaml' | wc -l)
    n_base=$(find "$STAGE/workspaces/heavy_base" -mindepth 1 -maxdepth 1 \
        -type d | wc -l)
    n_base_eda=$(find "$STAGE/workspaces/heavy_base_eda" -mindepth 1 -maxdepth 1 \
        -type d | wc -l)
    if [ "$n_compose" != "77" ] || [ "$n_base" != "77" ] \
        || [ "$n_base_eda" != "23" ]; then
        echo "error: heavy mismatch: compose=$n_compose base=$n_base" \
            "base_eda=$n_base_eda" >&2
        exit 1
    fi
fi

# All 1289 registered tasks must have a JSONL row; 516 non-runnable ones must
# also keep their materials (heavy EDA additionally keeps its initial tree).
n_ids=$(cat "$STAGE"/data/*.jsonl | grep -c '"id"')
if [ "$n_ids" != "1289" ]; then
    echo "error: expected 1289 registered tasks, found $n_ids" >&2
    exit 1
fi
for split in cvdp_agentic_eda:61 cvdp_nonagentic_eda:187 \
        cvdp_heavy_eda:23 hwe_opentitan:245; do
    name="${split%%:*}"
    want="${split##*:}"
    got=$(find "$STAGE/materials/$name" -mindepth 1 -maxdepth 1 -type d | wc -l)
    if [ "$got" != "$want" ]; then
        echo "error: $name materials=$got want=$want" >&2
        exit 1
    fi
done

echo "staged: $STAGE"
du -sh "$STAGE"
