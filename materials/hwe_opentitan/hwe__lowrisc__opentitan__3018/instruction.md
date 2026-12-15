## Description
The OpenTitan AES IP can carry initialization-vector and counter readiness state across a write to its shadowed control register `CTRL_SHADOWED` when the block is used in automatic mode (`MANUAL_OPERATION=0`), where the engine starts as soon as it believes the required inputs are available. After one message completes, software can reconfigure the AES block while it is idle for a new message, but the new message is not always treated as requiring a fully new Counter (CTR) mode initialization vector.

## Expected Behavior
A write to `CTRL_SHADOWED` while the AES block is idle must establish a new message context for automatic mode. If the next message is configured for CTR mode, the AES block must not start encryption when input data arrives until all four 32-bit words of the new 128-bit initialization vector (IV) or counter value have been written after that control-register update.

## Actual Behavior
If software finishes an Electronic Codebook (ECB) message, waits for the AES block to return idle, rewrites `CTRL_SHADOWED` for a CTR-mode message, writes only part of the new IV/counter value, and then writes input data, the AES engine can start the CTR operation before the remaining IV words are written. The operation then uses a partially updated IV/counter, with unwritten words still coming from the earlier message state, and produces the wrong ciphertext.

## Affected Function
AES IP automatic-mode message sequencing, specifically the control logic that tracks IV/counter validity across `CTRL_SHADOWED` updates and mode changes.

## Trigger Condition
Back-to-back automatic-mode messages where the first message is ECB and the next message is CTR, with the AES unit idle between them, and software provides the second message's input block before completing all four IV/counter register writes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
