## Description
The OpenTitan key manager (`keymgr`) control finite-state machine mishandles an in-flight `OpAdvance` operation that performs the initial transition from `StReset` to `StInit`. If the life cycle controller disables the key manager by deasserting the key manager enable signal (`keymgr_en`) before that initial advance has finished, the block can abandon initialization and enter an invalid state while still reporting the advance as successful.

## Expected Behavior
If `keymgr_en` drops while the `StReset` to `StInit` advance is still in progress, that advance must be marked as an error, not as a successful completion. In this situation, the key manager may move to `StInvalid` and wipe key material because it has been disabled, but software-visible `OP_STATUS` must report that the in-flight operation failed.

## Actual Behavior
When `keymgr_en` is deasserted during an in-progress `StReset` to `StInit` advance, the key manager updates its state to `StInvalid` and wipes keys, yet `OP_STATUS` can still report success and no operation error is recorded.

## Trigger Condition
Start an `OpAdvance` from `StReset`, then disable the key manager before the transition reaches `StInit`. The bug is specific to the initial reset-to-init advance while that operation is still in flight.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
