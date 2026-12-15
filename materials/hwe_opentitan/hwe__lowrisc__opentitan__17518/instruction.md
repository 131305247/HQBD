## Description
The KMAC (Keccak Message Authentication Code) IP has a bug in its entropy acquisition path to the EDN (Entropy Distribution Network). In `EntropyModeEdn` (the mode where KMAC requests entropy from EDN), software uses `entropy_period.wait_timer` to control how long KMAC waits for an EDN response before reporting `ErrWaitTimerExpired`; a value of 0 disables that timeout. If software issues an EDN entropy request with `wait_timer` set to 0 and then rewrites `entropy_period.wait_timer` to a non-zero value while that same EDN request is still pending, KMAC can treat the already outstanding request as if its wait timer had expired.

## Expected Behavior
Changing `entropy_period.wait_timer` from 0 to a non-zero value while an EDN request is already outstanding must not cause `ErrWaitTimerExpired` for that in-flight request. A request that started while the wait timer was disabled must continue waiting for the EDN response and complete without a wait-timer-expired error if the EDN response arrives. `ErrWaitTimerExpired` should only be reported for an EDN wait interval during which a non-zero timeout was already in effect and that timeout actually expires.

## Actual Behavior
If an EDN request is pending and software rewrites `entropy_period.wait_timer` from 0 to a non-zero value before the EDN response arrives, KMAC can immediately report `ErrWaitTimerExpired` even though the outstanding request started with the timeout disabled and the newly written non-zero timeout has not elapsed.

## Affected Function
This affects the KMAC entropy acquisition logic that waits for EDN responses in `EntropyModeEdn`, specifically the handling of `entropy_period.wait_timer` for an outstanding EDN request.

## Trigger Condition
The bug is triggered when KMAC is operating in `EntropyModeEdn`, `entropy_period.wait_timer` is 0 when an EDN entropy request becomes outstanding, and software changes `entropy_period.wait_timer` to a non-zero value before that same request receives its EDN response.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
