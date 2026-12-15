## Description
The Entropy Distribution Network (EDN) software command interface can expose a stale ready indication for firmware-issued Cryptographically Secure Random Number Generator (CSRNG) commands. In EDN Software Port Mode, firmware writes command words through `SW_CMD_REQ` and polls `SW_CMD_STS.CMD_RDY` to decide whether EDN is ready to accept the next command. A TileLink Uncached Lightweight (TL-UL) status read that follows immediately after a `SW_CMD_REQ` write can still observe `CMD_RDY=1`, even though the write has already been accepted and EDN should no longer advertise readiness for another command.

## Expected Behavior
After each command word write to `SW_CMD_REQ` in Software Port Mode, `SW_CMD_STS.CMD_RDY` must de-assert immediately so that an immediate status poll cannot capture the old ready state. `CMD_RDY` should return to `1` only when EDN is actually ready to accept the next command.

## Actual Behavior
`SW_CMD_STS.CMD_RDY` can remain high briefly after a `SW_CMD_REQ` write. As a result, firmware polling the status register right behind the write may see a false ready indication and conclude that another command can be issued too early.

## Affected Function
The bug affects the EDN software-port CSRNG command status path, specifically the `SW_CMD_STS.CMD_RDY` next-command readiness indication associated with `SW_CMD_REQ` writes.

## Trigger Condition
The issue appears when EDN is operating in Software Port Mode, `SW_CMD_STS.CMD_RDY` is already high, firmware writes a CSRNG command word to `SW_CMD_REQ` (including a single-word command), and firmware or a TL-UL read path polls `SW_CMD_STS` immediately after the write.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
