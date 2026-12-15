## Description
In the OpenTitan `spi_device` IP, the flash-mode `LAST_READ_ADDR` control/status register (CSR) does not reliably report the address of the last byte that the SPI host read from the read buffer. Instead, the register can retain an address value that was latched earlier during read-command processing, before the transaction has finished returning data.

## Expected Behavior
After a flash-mode read-buffer transaction completes, `LAST_READ_ADDR` must equal the host-visible address of the final byte returned to the SPI host from the read buffer. If a read command starts at address `A` and returns `N` bytes from the read buffer, software should observe `LAST_READ_ADDR = A + N - 1` after the transaction.

## Actual Behavior
`LAST_READ_ADDR` reflects the earlier latched read-command address state rather than the final byte address that was actually returned. In multi-byte read-buffer transactions, software can therefore observe the starting command address instead of the address of the last byte delivered to the host.

## Affected Function
This affects the `spi_device` flash-mode read-command path, specifically the logic that updates the `LAST_READ_ADDR` CSR for read-buffer transactions. The linked issue history also ties this bug to the same address-latching path used when distinguishing read-buffer accesses from mailbox-region accesses.

## Trigger Condition
The bug appears when the SPI host performs a flash-mode read that returns data from the read buffer, especially when more than one data byte is returned and software inspects `LAST_READ_ADDR` after the transaction.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
