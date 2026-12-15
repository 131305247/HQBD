## Description
The OpenTitan Hash-based Message Authentication Code (HMAC) IP can hang while finalizing a SHA-256 hash when software writes the last message word into the HMAC message FIFO, waits briefly, and only then issues `HMAC_CMD_HASH_STOP_BIT`, the command that tells the hardware that no more message data is coming. The affected functionality is the SHA-2 finalization path inside the HMAC IP.

## Expected Behavior
After the last message word has been accepted, issuing `HMAC_CMD_HASH_STOP_BIT` after a short delay must still finalize the pending message block, report that the hash operation is complete, and return the HMAC IP to idle. In software-visible terms, the idle bit in `HMAC.STATUS` (`hmac_idle`) must become set again instead of remaining cleared. This must also hold when the message length is exactly one full 512-bit SHA-256 block.

## Actual Behavior
With a short delay between the final FIFO write and `HMAC_CMD_HASH_STOP_BIT`, the hash operation can remain stuck in a non-idle state. Completion is never reported, `HMAC.STATUS.hmac_idle` stays cleared, and software waiting for the HMAC hardware to become idle can block indefinitely.

## Trigger Condition
This occurs when a block-aligned SHA-256 message is written to the HMAC message FIFO, the final 32-bit word completes the last 512-bit block, no further message words are written, and `HMAC_CMD_HASH_STOP_BIT` is issued only after a small delay such as interrupt latency.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
