## Description
OpenTitan Key Manager uses shadowed Control and Status Registers (CSRs) for critical configuration fields. A shadowed CSR keeps redundant internal copies so that a storage mismatch can be detected as a fault. In the Key Manager, `RESEED_INTERVAL_SHADOWED` is one such register.

## Expected Behavior
If `RESEED_INTERVAL_SHADOWED` is already in a storage-error condition because its redundant copies no longer match, a later software write to that same CSR must be blocked. The register value exposed through the CSR interface must remain unchanged after the write attempt.

## Actual Behavior
After corrupting one internal copy of `RESEED_INTERVAL_SHADOWED` so that the register enters the storage-error condition, a normal software write to `RESEED_INTERVAL_SHADOWED` can still change the register value.

## Affected Function and Trigger
The bug affects the shadowed-register handling used by the Key Manager, as observed on `RESEED_INTERVAL_SHADOWED`. It is triggered when one redundant copy of that shadowed CSR is corrupted to create a storage mismatch, the storage error is detected, and software then writes a new value to the same CSR.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
