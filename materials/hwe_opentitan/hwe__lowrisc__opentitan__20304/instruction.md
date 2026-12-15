## Description
The bug is in the Entropy Distribution Network (EDN) auto request shutdown path. In auto request mode, EDN stores the programmed `GENERATE_CMD` and `RESEED_CMD` sequences in replay FIFOs so it can resend them to the Cryptographically Secure Random Number Generator (CSRNG). When firmware disables EDN by clearing `CTRL.EDN_ENABLE` while auto request mode is still configured, the EDN main state machine can return to `Idle` without clearing those replay FIFOs.

## Expected Behavior
Disabling EDN must fully terminate the current auto request session. Once the disable transition completes and the EDN main state machine reaches `Idle`, both auto-command replay FIFOs for `GENERATE_CMD` and `RESEED_CMD` must be empty, just as they are after `CTRL.CMD_FIFO_RST`, after boot-time completion, or after leaving auto request mode by clearing `CTRL.AUTO_REQ_MODE`. No command words from the previous auto request session should remain queued after the block has been disabled.

## Actual Behavior
If EDN is disabled directly from an active auto request state, stale generate and reseed command words can remain queued even after the block returns to `Idle`. The disable path does not leave the EDN in a clean disabled state.

## Affected Function
The affected logic is the EDN auto request control path, specifically the EDN main state machine and the replay FIFOs that hold automatic `generate` and `reseed` commands for CSRNG traffic.

## Trigger Condition
Program EDN for auto request mode, populate the `GENERATE_CMD` and `RESEED_CMD` replay FIFOs, and then disable EDN by clearing `CTRL.EDN_ENABLE` without first leaving auto request mode through `CTRL.AUTO_REQ_MODE`. The bug appears when the disable path forces the EDN main state machine back to `Idle` from an active auto request state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
