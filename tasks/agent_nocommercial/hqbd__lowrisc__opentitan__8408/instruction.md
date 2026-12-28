## Description
The bug is in the SPI Device IP's Trusted Platform Module (TPM)-over-Serial Peripheral Interface (SPI) path, specifically the address-decode logic that determines the TPM locality for FIFO-mode reads. The locality is encoded in address bits `[15:12]` and is used to decide whether a read to a TPM register that is returned directly by hardware, such as `TPM_ACCESS_x`, should be served normally or rejected as an invalid-locality access.

## Expected Behavior
When invalid-locality checking is enabled, a FIFO-mode TPM read to a hardware-returned register must not be handled as a normal register read if the locality field is unsupported. For a request in the TPM register space (address prefix `0xD4`) with an unsupported locality, such as locality `5` when only localities `0` through `4` are valid, the returned read data bytes must come from the invalid-locality response and therefore be `0xFF`, rather than exposing the selected register contents.

## Actual Behavior
The locality is not captured at the correct point in the address phase. As a result, a read with an unsupported locality can still be classified as a normal hardware-register access. In that case, the SPI Device returns non-`0xFF` register data for a transaction that should have been rejected as an invalid-locality read.

## Trigger Condition
This occurs on the SPI Device TPM interface in FIFO mode when invalid-locality checking is enabled and the host issues a read in the TPM register space to a hardware-returned register with an unsupported locality encoded in address bits `[15:12]`. A read to `TPM_ACCESS_x` with locality `5` is one concrete failing case.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
