## Description
The OpenTitan `keymgr_dpe` (Key Manager DPE) IP mishandles a software-triggered disable operation after the block has been initialized and a valid internal key slot exists. A disable request is legal from the `Available` working state, but the command does not complete as a successful disable sequence.

## Expected Behavior
When software programs `CONTROL_SHADOWED.OPERATION` to `Disable` and starts the command while `keymgr_dpe` is in the `Available` state, the software-visible operation status must complete as `OpDoneSuccess`, the exposed working state must become `Disabled`, and the internal key slots maintained by `keymgr_dpe` must be erased as part of entering `Disabled`.

## Actual Behavior
After a prior `Advance` operation has moved `keymgr_dpe` into `Available` and populated an internal key slot, issuing `Disable` moves the working state toward `Disabled` but does not complete as a clean successful operation. The software-visible operation status does not report successful completion for the disable command (reported observations for this bug include the status remaining `OpWip` or reaching a failure status instead of `OpDoneSuccess`), and the internal key slots are left uncleared.

## Affected Function
This affects the `keymgr_dpe` disable-command path: the control and operation-state logic that accepts a disable request in the `Available` state, reports completion status to software, and wipes internal key slots when entering `Disabled`.

## Trigger Condition
The bug is triggered when software issues a `Disable` operation from the `Available` state, especially after an `Advance` operation has created a valid internal key slot.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
