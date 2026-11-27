# harness/hwe

HWE task generation is implemented directly in `tools/build_tasks.py`.

For each case it writes:

- `tests/tb_script.sh` from the held-out `tb_script`;
- `tests/prepare_script.sh` when the record has a prepare script;
- `tests/expected_tests.json` with the fail-to-pass test names;
- `tests/check_reward.py` to parse `TEST: ... PASS/FAIL`;
- `solution/solve.sh` from `fix_patch` (oracle only).

`tests/test.sh` captures the agent diff, resets to the recorded base SHA, runs
the prepare script, reapplies the diff, runs the hidden test, and writes
`/logs/verifier/reward.txt`.
