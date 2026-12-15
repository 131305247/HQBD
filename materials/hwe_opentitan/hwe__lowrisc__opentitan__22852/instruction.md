## Description
OpenTitan's Hash-based Message Authentication Code (HMAC) IP includes a `WIPE_SECRET` register that is intended to clear sensitive internal state. The affected functionality is the secure-wipe behavior in the internal Secure Hash Algorithm 2 (SHA-2) datapath, `prim_sha2`, which is responsible for maintaining the hash state and digest value used by the HMAC IP.

## Expected Behavior
When software writes a 32-bit value to `WIPE_SECRET`, the internal values covered by the wipe operation must be overwritten with that written value. For the `prim_sha2` portion of the HMAC IP, the wiped hash or digest state must therefore become the provided wipe value and must not depend on the previous contents.

## Actual Behavior
The HMAC IP is inconsistent in how it applies `WIPE_SECRET`: the secret-key path is overwritten with the provided value, but the `prim_sha2` secure-wipe path combines the existing internal SHA-2 values with `WIPE_SECRET` using XOR. As a result, the post-wipe hash or digest state still depends on the pre-wipe contents instead of being deterministically reset to the written wipe value.

## Trigger Condition
This bug is triggered when the HMAC IP has already processed data or otherwise contains non-default SHA-2 state, and software then writes `WIPE_SECRET` to request a secure wipe. The failure is observable after a prior hash or digest value exists and the wipe is expected to clear that state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
