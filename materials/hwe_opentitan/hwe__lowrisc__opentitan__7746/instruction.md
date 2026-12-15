## Description
The OpenTitan Key Manager sideload key controller provides hardware keys directly to downstream IP blocks such as AES (Advanced Encryption Standard), KMAC (Keccak Message Authentication Code), and OTBN (OpenTitan Big Number Accelerator) without exposing the key material to software. A per-destination sideload clear request is intended to invalidate only the selected destination's sideload key, not every sideloaded key held by the controller.

## Expected Behavior
If multiple sideload destinations currently hold valid keys, clearing one destination must invalidate only that destination. For example, when both AES and OTBN have valid sideload keys, issuing sideload_clear for OTBN must make the OTBN sideload key invalid while the AES sideload key remains valid.

## Actual Behavior
A clear request for one sideload destination can also make another destination lose its valid sideload key. In the reported case, after both AES and OTBN hold valid sideload keys, issuing sideload_clear for OTBN can cause the AES sideload key to become invalid as well.

## Affected Function
The bug is in the Key Manager sideload key control logic that maintains per-destination sideload key validity for the AES, KMAC, and OTBN outputs.

## Trigger Condition
The failure occurs when at least two sideload destinations have been loaded with valid keys and software issues a targeted clear for only one of them, such as clearing OTBN while AES still holds a valid sideload key.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
