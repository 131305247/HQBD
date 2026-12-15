## Description
The Reset Manager (RSTMGR) exposes an `ERR_CODE` status register that records internal faults. One of its bits, `ERR_CODE.fsm_err`, is set when RSTMGR detects a finite-state machine (FSM) error such as an invalid FSM state.

## Expected Behavior
When hardware asserts `ERR_CODE.fsm_err`, a concurrent software access to `ERR_CODE` must not clear that newly reported fault. After the concurrent hardware update and software transaction complete, `ERR_CODE.fsm_err` must still read back as `1` so software can observe the error.

## Actual Behavior
Because `ERR_CODE` is implemented as a write-one-to-clear (RW1C) register, software can write `1` to `ERR_CODE` at the same time that hardware raises `fsm_err`. In that corner case, the newly detected FSM error can be cleared immediately, so `ERR_CODE.fsm_err` reads back as `0` even though the fault was just reported.

## Affected Function
This bug affects the Reset Manager (RSTMGR) CSR block, specifically the `ERR_CODE` register's `fsm_err` bit and the path that reports internal FSM faults into that register.

## Trigger Condition
The failure occurs when software writes to `ERR_CODE` while RSTMGR hardware asserts `ERR_CODE.fsm_err`, for example when an invalid FSM state is detected at the same time that software writes `1` to the `fsm_err` bit.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
