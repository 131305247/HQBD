## Description
The OpenTitan Hash-based Message Authentication Code (HMAC) IP exposes a top-level idle status that is consumed by the clock manager (`clkmgr`) and by software. That idle status is not properly connected to activity on the HMAC message-input path, so the HMAC block can report idle even when message work is already pending.

## Expected Behavior
Immediately after reset, the HMAC block may report idle while no message work is pending. Once the HMAC message packer has a pending write for the message first-in, first-out (FIFO) queue, the exported HMAC idle status must deassert to indicate that the block is no longer idle.

## Actual Behavior
The exported HMAC idle status can remain asserted after reset even when the message packer already has a valid word waiting to be written into the message FIFO. This makes the HMAC IP appear quiescent too early to logic that depends on the idle indication.

## Trigger Condition
The bug is triggered after reset when the HMAC message packer presents a pending write toward the message FIFO.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
