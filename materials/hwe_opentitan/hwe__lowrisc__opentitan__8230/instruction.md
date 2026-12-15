## Description
The OpenTitan flash controller contains a life cycle manager submodule, `flash_ctrl_lcmgr`, that sequences the Return Material Authorization (RMA) flash wipe flow. In the affected implementation, the RMA transition finite-state machine (FSM) is encoded in a way that allows a single-bit state upset to turn one valid RMA state into another valid RMA state, so the corruption can be mistaken for a legal transition.

## Expected Behavior
Any single-bit corruption of the stored RMA transition state must be treated as a fatal life cycle manager fault. The module must not accept the corrupted encoding as a valid next RMA step, and it must assert the life cycle manager's fatal error indication instead of remaining in its normal no-error state.

## Actual Behavior
With the legacy RMA FSM encoding, a one-bit upset can move the FSM from one legal state encoding to another. When that happens, `flash_ctrl_lcmgr` continues as if the new state were valid, so the state corruption is not detected as fatal.

## Affected Function
The bug affects the OpenTitan flash controller's life cycle manager submodule, `flash_ctrl_lcmgr`, specifically the RMA transition FSM that controls the secure wipe sequence.

## Trigger Conditions
The bug is triggered by a transient single-bit upset in the stored RMA FSM state. A representative boundary case is an upset while the module is idle before RMA processing starts: the idle-state encoding flips to a different valid RMA state encoding, and the module does not report the corruption as a fatal error.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
