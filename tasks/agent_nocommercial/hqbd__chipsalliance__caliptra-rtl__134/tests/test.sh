#!/bin/bash
set -u

REPO="/home/caliptra-rtl"
BASE_SHA="bba1ef529e8153192bd1f25d33f9951d8dceb3c7"
VERIFIER_DIR=/logs/verifier
mkdir -p "$VERIFIER_DIR"
echo 0 > "$VERIFIER_DIR/reward.txt"

# Prefer the base commit recorded inside the PR image; fall back to the
# dataset record when the image does not expose it.
for candidate in /home/base_commit.txt "/home/caliptra-rtl_base_commit.txt"; do
    if [ -f "$candidate" ]; then
        image_sha="$(cat "$candidate" 2>/dev/null || true)"
        if [ -n "$image_sha" ]; then
            BASE_SHA="$image_sha"
            break
        fi
    fi
done

cd "$REPO" || exit 1

if ! grep -q "HQBD_BENCH_EXCLUDE" .git/info/exclude 2>/dev/null; then
cat >> .git/info/exclude << 'EXCLUDE'
# HQBD_BENCH_EXCLUDE
.keep
build/
build*/
obj_dir/
sim_build/
jgproject/
_build/
scratch/
csrc/
simv
simv.*
simv.daidir/
DVEfiles/
ucli.key
transcript
*.vcd
*.fst
*.vlt
*.verilator_*
.claude/
.codex/
.aider*
*.log
*.swp
*~
*.bak
__pycache__/
.pytest_cache/
.venv/
.cache/
.Xil/
EXCLUDE
fi

# Capture the agent's workspace before resetting to the base commit.
git -c core.fileMode=false add -A >/dev/null 2>&1 || true
git -c core.fileMode=false diff "$BASE_SHA" --cached --no-ext-diff --no-color     > /tmp/model.patch || true

# Restore the baseline. The published image already ran prepare_script at build
# time and committed the result as the baseline commit, with git history and
# submodule metadata flattened. Re-running prepare here would try to clone
# submodules into non-empty directories and fail.
git reset --hard "$BASE_SHA" >/dev/null 2>&1 || true
git clean -fd >/dev/null 2>&1 || true

# Re-apply the agent's changes and run the hidden test.
if [ -s /tmp/model.patch ]; then
    git apply --whitespace=nowarn /tmp/model.patch || exit 1
fi

bash /tests/tb_script.sh > "$VERIFIER_DIR/tb.log" 2>&1
tb_rc=$?
cat "$VERIFIER_DIR/tb.log"

python3 /tests/check_reward.py "$VERIFIER_DIR/tb.log" "$tb_rc"
exit $?
