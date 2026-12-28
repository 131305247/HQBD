## Description
The bug is in the KMAC (Keccak Message Authentication Code) IP's masked `keccak_round` logic, which uses a `rand_valid`/`rand_consumed` handshake to obtain fresh masking randomness during a round. In the failing case, the round can behave as if a new masking random value has been consumed even after `rand_valid` has gone low, so the round continues with no confirmed fresh randomness available.

## Expected Behavior
Whenever the masked `keccak_round` reaches a step that requires a new masking random value, it must not consume that value unless `rand_valid` is high. If `rand_valid` is low at that point, the round must stall in place, keep `rand_consumed` low, and keep `complete` low. After `rand_valid` returns high, the round may consume the randomness, resume, and eventually finish.

## Actual Behavior
Under the affected condition, the masked round can assert `rand_consumed` or continue progressing while `rand_valid` is low. This breaks the intended entropy handshake and lets the round move forward without verified fresh masking randomness.

## Trigger Condition
This occurs in the masked `keccak_round` path after the round has already consumed one batch of masking randomness and then reaches the next step that requires another batch while `rand_valid` is low.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
