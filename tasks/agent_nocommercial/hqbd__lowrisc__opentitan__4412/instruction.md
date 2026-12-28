## Description
The affected logic is the KMAC (Keccak Message Authentication Code) message-input ownership and arbitration around the `MSG_FIFO` window. `MSG_FIFO` is the memory window software uses to stream message data into KMAC. That path is shared with the Key Manager (KeyMgr) application interface, and software does not own the software message path until it has issued the KMAC start command (`CmdStart`).

## Expected Behavior
If software writes to `MSG_FIFO` before issuing `CmdStart`, the TileLink Uncached Lightweight (TL-UL) write must complete instead of leaving the bus transaction outstanding. KMAC must reject the access as invalid software use of `MSG_FIFO` and record a software-visible error code for that condition.

## Actual Behavior
On the affected implementation, a software write to `MSG_FIFO` while KMAC is idle and the software path has not been selected can wait indefinitely for the ready/response handshake. This wedges the TL-UL interconnect and prevents software from recovering by issuing `CmdStart` afterward, because the original write never completes.

## Trigger Conditions
KMAC is idle, no software `CmdStart` has been issued for the operation, and software performs a write to the `MSG_FIFO` window.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
