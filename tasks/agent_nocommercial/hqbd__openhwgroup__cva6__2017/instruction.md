## Description
In CVA6 configurations that do not implement supervisor mode, the machine interrupt-enable CSR (`mie`) still accepts the supervisor interrupt-enable fields `SSIE`, `STIE`, and `SEIE` as if they were implemented. Software can write these bits and observe them in the CSR state even though the core has no S-mode.

## Expected Behavior
When supervisor mode is not present, the supervisor interrupt-enable fields in `mie` must behave as unimplemented, read-only-zero bits. Writes to `SSIE`, `STIE`, and `SEIE` must be ignored, reads of those fields must return zero, and a write that mixes supported machine interrupt-enable bits with these unsupported supervisor bits must retain only the supported machine-level enables.

## Actual Behavior
On configurations without supervisor support, writing `mie` with `SSIE`, `STIE`, or `SEIE` set causes those bits to remain set in the CSR readback instead of reading as zero. The CSR access itself succeeds, but the visible `mie` value incorrectly reports supervisor interrupt enables that should not exist on this core configuration.

## Affected Function
CSR interrupt-enable handling for the `mie` CSR, specifically the masking of privilege-dependent interrupt-enable fields.

## Trigger Condition
The bug is triggered when CVA6 is built without the S privilege level and software writes the `mie` CSR with any of the supervisor interrupt-enable bits set, including mixed writes that contain both machine-level interrupt-enable bits and `SSIE`/`STIE`/`SEIE`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
