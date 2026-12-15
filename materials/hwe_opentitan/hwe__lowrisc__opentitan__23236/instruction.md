## Description
In the OpenTitan HMAC (Hash-based Message Authentication Code) IP, invalid software start requests are not reported to software consistently. If software programs an invalid hashing configuration and then issues `hash_start`, the block may fail to present the expected software-visible error condition, or it may report a different start-related error instead of the configuration error. Invalid configurations include a `CFG.digest_size` setting that does not select a valid Secure Hash Algorithm 2 (SHA-2) mode, HMAC mode with no valid key length selected, and HMAC-SHA-256 configured with a 1024-bit key, which is not supported.

## Expected Behavior
When software issues `hash_start` with one of these invalid configurations, the HMAC IP must reject the request immediately, set `INTR_STATE.hmac_err`, and latch `ERR_CODE` to `SwInvalidConfig`. If the HMAC error interrupt is enabled, the `hmac_err` interrupt output must assert as well. This behavior must remain deterministic even when another start-time error condition is present at the same time, such as SHA being disabled or a hash operation already being active; in those cases, `SwInvalidConfig` must still be the reported error.

## Actual Behavior
With certain invalid `hash_start` requests, the software-visible error indication is not reliable. Software can observe a missing HMAC error event or receive another start-related error code instead of `SwInvalidConfig`, which breaks error handling for invalid start requests.

## Affected Function
The bug affects the HMAC IP command-validation and error-reporting path for start requests, specifically the logic that drives `INTR_STATE.hmac_err`, the `hmac_err` interrupt, and `ERR_CODE`.

## Trigger Conditions
This is triggered when software writes an invalid HMAC/SHA-2 configuration and then issues `hash_start`, especially when that invalid configuration overlaps with another start-related error condition.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
