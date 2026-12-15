## Description
The OpenTitan KMAC (Keccak Message Authentication Code) IP can be controlled either through its software-visible command/register interface or through an internal application interface used by other hardware blocks. In the software-controlled hashing flow, an illegal software command issued while the block is still in the Idle state can be classified as an application-interface error even when no application-interface request is active. This misclassifies the failure reported through the `ERR_CODE` error-status register.

## Expected Behavior
When KMAC is idle and the internal application interface is inactive, software may begin a software-controlled hash operation only with `CmdStart`. If software writes any other command in that state, including `CmdManualRun`, the KMAC IP must latch an `ERR_CODE` value that classifies the event as an invalid software command sequence for the software-controlled hashing flow. The error information must also preserve the offending command value.

## Actual Behavior
If software writes `CmdManualRun` from the Idle state before any `CmdStart`, KMAC can instead classify the event as the application-interface error intended for commands issued while the application interface is active, even though the application interface is not in use.

## Affected Function
This bug affects the KMAC IP's software command validation and error classification logic for commands issued from the Idle state.

## Trigger Condition
The bug is triggered when software uses the command register interface while KMAC is idle, no application-interface transaction is active, and software writes a non-`CmdStart` command such as `CmdManualRun`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
