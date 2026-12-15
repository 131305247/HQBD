## Description
The bug affects the SPI_DEVICE IP's internally handled Read SFDP (Serial Flash Discoverable Parameters, opcode `0x5A`) path, specifically the flash-read datapath between `spi_readcmd` and `spid_readsram` that serves bytes from the SFDP region of the internal dual-port SRAM (DPSRAM).

## Observed Behavior
When an external SPI master performs a multi-byte SFDP read, the byte stream returned by SPI_DEVICE can be shifted relative to the contents stored in the SFDP SRAM region. The memory contents are correct, but the bytes driven on the SPI interface do not match the requested address sequence.

## Expected Behavior
After the 24-bit SFDP address has been accepted, SPI_DEVICE should return the bytes stored at that address and each following address in order, with no skipped, duplicated, or shifted bytes. For example, an 8-byte read starting at address `0x000080` should return the eight bytes stored at `0x000080` through `0x000087` in that same order.

## Trigger Condition
The failure appears when the Read SFDP command transitions from address capture into continuous multi-byte data output. It is observable on sequential SFDP reads, including an aligned 8-byte transfer starting at `0x000080`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
