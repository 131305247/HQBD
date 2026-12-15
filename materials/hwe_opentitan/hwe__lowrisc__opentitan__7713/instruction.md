## Description
The OpenTitan AES IP's `CTRL_SHADOWED` register is a shadowed control register in the AES core. A shadowed register is programmed by writing the same value twice; if the two writes do not match, the AES IP must raise an update error alert. The bug affects how `CTRL_SHADOWED` behaves when only one field differs between the two shadow writes.

## Expected Behavior
While AES is idle, if software performs the two-write update of `CTRL_SHADOWED` and only `MANUAL_OPERATION` differs between the first and second write, the AES IP must still raise the update error alert, but only the mismatching field may be rejected. The fields that matched in both writes, specifically `OPERATION`, `MODE`, and `KEY_LEN` in this scenario, must commit to their new values. A read of `CTRL_SHADOWED` before reset must therefore show the newly written values for `OPERATION`, `MODE`, and `KEY_LEN`, while `MANUAL_OPERATION` remains at its previously committed value.

## Actual Behavior
In the current AES implementation, a mismatch in a single `CTRL_SHADOWED` field causes the entire register update to be discarded. The alert is raised, but a later read returns the old value for fields that matched in both writes instead of preserving their new values.

## Trigger Condition
This occurs when the AES block is idle and software performs the normal two-write update of `CTRL_SHADOWED` with matching values for `OPERATION`, `MODE`, and `KEY_LEN`, but a different value for `MANUAL_OPERATION` in the second write.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
