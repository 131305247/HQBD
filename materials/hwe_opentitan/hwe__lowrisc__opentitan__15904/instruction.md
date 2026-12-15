## Description
The OpenTitan key manager (keymgr) has a sideload key controller that delivers hardware-generated keys directly to AES (Advanced Encryption Standard), KMAC (Keccak Message Authentication Code), or OTBN (OpenTitan Big Number Accelerator). Its `KEYMGR.SIDE_LOAD_SEL.CTRL.CONSISTENCY` protection does not reliably detect when the sideload key slot for an unselected destination becomes valid during a sideload key generation operation.

## Affected Function
The affected functionality is the key manager sideload path, specifically the destination-consistency check for the AES, KMAC, and OTBN sideload key slots.

## Expected Behavior
During a hardware-output (sideload) key generation operation, only the sideload slot for the selected destination may assert `valid`. If any other destination's sideload slot asserts `valid` while the operation is in progress, the key manager must report a side-load selection consistency fault for that operation.

## Actual Behavior
The current implementation can miss this condition, so an unselected destination's sideload slot may assert `valid` without the key manager reporting the corresponding side-load selection fault.

## Trigger Conditions
This is triggered during a sideload key generation operation when the command targets one hardware consumer, but the sideload slot for a different consumer asserts `valid` before the operation completes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
