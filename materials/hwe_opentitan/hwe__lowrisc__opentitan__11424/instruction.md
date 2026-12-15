## Description
The OpenTitan Key Manager (`keymgr`) issues one decoded command to its Keccak Message Authentication Code (`KMAC`) interface for each operation. For identity-generation and output-generation requests, that command is represented by a one-hot internal selection. Once a KMAC transaction has started, the in-flight command must remain identical to the command implied by the original software-programmed operation.

## Expected Behavior
After `keymgr` launches a KMAC transaction, the one-hot command delivered to the KMAC interface must stay unchanged until that transaction completes. In particular, if software starts an identity-generation operation (`OpGenId`), the in-flight request must remain an identity-generation request for the full transaction. If the command changes to a different legal one-hot value before completion, `keymgr` must treat this as a fatal command-consistency fault: the operation must end with `OP_STATUS` reporting failure, `FAULT_STATUS.CMD` set, and the key manager entering the terminal `Invalid` working state rather than accepting the altered command.

## Actual Behavior
In the buggy implementation, `keymgr` checks that the command is one-hot, but does not continuously verify that the active KMAC command still matches the command that started the transaction. A request can therefore begin as one legal command and later appear as a different legal one-hot command without triggering the fatal command-consistency fault. In that case, the operation is not forced onto the `OP_STATUS` failure, `FAULT_STATUS.CMD`, and `Invalid`-state path described above.

## Affected Function
This affects the `keymgr` KMAC command interface, specifically the in-flight command-consistency check for identity-generation and output-generation operations.

## Trigger Condition
The bug is triggered when a valid generation request has already launched a KMAC transaction and, before KMAC signals completion, the internal one-hot command changes to a different legal command. A concrete failing case is an identity-generation request (`OpGenId`) whose in-flight KMAC command changes to a non-identity generate command while the transaction is still active.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
