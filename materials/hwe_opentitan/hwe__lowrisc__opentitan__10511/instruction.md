## Description
The OpenTitan AES IP mishandles fatal alerts that originate in AES control logic outside the cipher core. If such an unrecoverable fault is detected while a block encryption or decryption operation is already running, the top-level AES controller raises a fatal alert, but the cipher-core control finite state machine (FSM) does not immediately treat that alert as a terminal condition.

## Affected Function
The affected logic is the AES cipher-core control FSM and the interface that propagates fatal alerts from the top-level AES controller into an active cipher-core operation.

## Expected Behavior
A fatal alert in the AES IP is unrecoverable for the current operation. If any AES logic raises a fatal alert while the cipher core is processing a block, the cipher-core control FSM must immediately enter its terminal error or lockup state and remain locked until reset, even when the fault originated outside the cipher core.

## Actual Behavior
When a fatal alert is raised by non-cipher-core AES logic during an active block operation, the AES IP reports the fatal condition, but the cipher-core FSM can continue its current round activity instead of locking immediately. Because the top-level controller stops the normal handshakes, the cipher core then stalls in an in-progress state instead of transitioning directly to its terminal error or lockup state.

## Trigger Condition
The bug is triggered when the cipher core has already started round processing for a block and a fatal alert is raised by AES control logic outside the cipher core, for example because an AES control-register value becomes invalid or corrupted during the operation.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
