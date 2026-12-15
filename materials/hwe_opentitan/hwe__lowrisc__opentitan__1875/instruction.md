## Description
The HMAC (Hash-based Message Authentication Code) IP incorrectly accepts software writes to the `MSG_FIFO` message input window on the TL-UL (TileLink Uncached Lightweight) bus before the HMAC start command (`CMD.hash_start`) has been issued.

## Expected Behavior
Before `CMD.hash_start`, a write to `MSG_FIFO` must be discarded and reported as the disallowed message-push software error (`SwPushMsgWhenDisallowed`, `0x5`). It must not consume internal message FIFO entries or block a later write to `CMD.hash_start`.

## Actual Behavior
When software writes message data while `CMD.hash_start` is still 0, the hardware can absorb those writes anyway. If enough invalid writes are issued to fill the internal message FIFO, later TL-UL accesses can be back-pressured and a `MSG_FIFO` write can hang, which can prevent software from issuing `CMD.hash_start` afterward.

## Affected Function
The bug affects the HMAC IP's software-visible `MSG_FIFO` ingress path and the logic that decides whether software is allowed to push message data before `CMD.hash_start`.

## Trigger Condition
The problem is triggered when software pushes message bytes into `MSG_FIFO` before starting a hash transaction, especially when enough invalid writes are issued to fill the message FIFO.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
