## Description
The bug is in the OpenTitan key manager IP's controller logic for asynchronous fatal faults while the block is idle. After the key manager completes its advance into the initialized working state and no operation is active, an asynchronous fatal fault, such as a register-file integrity error, is recorded but does not immediately force the controller out of that state.

## Affected Function
The affected functionality is the key manager controller's idle-time fault handling path: how it reacts to an asynchronous fatal fault when no key manager operation is currently running.

## Expected Behavior
An asynchronous fatal fault must not wait for an operation boundary. If the key manager is idle in its initialized working state when such a fault arrives, the controller must latch the fault indication and immediately enter the `Invalid` working state, rather than remaining initialized until a later command, a later operation, or some other later event.

## Actual Behavior
When the controller is idle after initialization and a register-file integrity fault is asserted, the fault indication is recorded, but the controller can remain in the initialized working state instead of promptly transitioning to `Invalid`.

## Trigger Condition
Bring the key manager to its initialized idle state by letting its advance complete, then inject an asynchronous fatal fault on the register-file integrity path while no operation is active. This idle-fault case should immediately move the controller to `Invalid`, but the buggy behavior leaves it in the pre-fault state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
