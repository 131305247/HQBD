## Description
In the OpenTitan flash controller, the life cycle manager logic that finishes an RMA (Return Material Authorization) entry mis-handles the final response phase. When the wipe flow completes and the controller simultaneously marks flash access as disabled for all future operations, the RMA completion path treats that normal post-RMA disabled condition as an invalid/error condition. The controller then leaves the final RMA response state immediately, so the RMA acknowledgement signal `rma_ack` is asserted for only one cycle instead of being held long enough for the life cycle controller to sample it.

## Expected Behavior
After a successful RMA entry, the flash controller should enter a disabled post-RMA state that blocks future flash operations without being treated as an invalid state. While RMA completion is being reported, `rma_ack` must remain asserted until the life cycle controller can observe the acknowledgement across the clock-domain crossing (CDC) handshake.

## Affected Functionality
This affects the flash controller's life cycle manager submodule responsible for RMA completion and the acknowledgement path from the flash controller back to the life cycle controller, especially the boundary between the final RMA response state and the post-RMA disabled state.

## Trigger Condition
The bug is triggered at the end of a successful RMA wipe sequence, when the controller enters the final RMA response phase and the same transition also disables subsequent flash access.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
