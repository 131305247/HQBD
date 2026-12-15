## Description
The SPI Device IP's Trusted Platform Module (TPM) frontend mishandles TPM reads to an unsupported locality. For a TPM register that the SPI Device hardware is supposed to answer directly, the hardware correctly returns `0xFF` for the invalid-locality read, but it also forwards the same command/address header into the firmware-visible TPM command/address path and can report that a TPM header is pending.

## Expected Behavior
When a TPM read uses an unsupported locality and the access is one that the SPI Device hardware resolves by returning `0xFF`, the transaction should be completed entirely in hardware. The SPI host should receive only `0xFF` response bytes, and no firmware-visible TPM pending state should be created: no command/address entry should be queued, no TPM header-not-empty interrupt or non-empty status should assert, and software should not need to clear any leftover state for that transaction.

## Actual Behavior
The SPI host receives the `0xFF` response for the invalid-locality read, but firmware still sees a pending TPM command/address/header indication for the same transaction. This leaves stale TPM state that software must clear even though the read was already completed in hardware, and it can interfere with later TPM transactions if it is left uncleared.

## Affected Function
The bug is in the SPI Device IP's TPM frontend logic that decides whether a TPM transaction is completed internally by hardware or uploaded to the firmware-visible TPM command/address path.

## Trigger Condition
This occurs when the SPI host issues a TPM read to an unsupported locality for a TPM register that the SPI Device hardware normally serves directly.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
