## Description
The OpenTitan key manager IP uses a transactional configuration write-enable register (`CFG_REGWEN`) to freeze operation-sensitive configuration after a key manager operation starts. In the affected implementation, the `SIDELOAD_CLEAR` register, which controls clearing of sideload key slots, is not covered by that transactional lock.

## Expected Behavior
Once software starts a key manager operation and hardware clears `CFG_REGWEN`, software writes to `SIDELOAD_CLEAR` must be ignored until the operation completes. If software attempts to write `SIDELOAD_CLEAR` while the key manager is in its in-progress wipe phase (`op_status == OpWip`), the stored register value must remain unchanged.

## Actual Behavior
`SIDELOAD_CLEAR` still accepts software writes while the key manager is busy and `CFG_REGWEN` is low. In particular, a write during `OpWip` updates the register value instead of being blocked.

## Trigger Condition
Start a key manager advance operation, wait until the operation reaches the wipe phase (`op_status == OpWip`) where `CFG_REGWEN` is already low, and then perform a software write to `SIDELOAD_CLEAR` before the operation finishes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
