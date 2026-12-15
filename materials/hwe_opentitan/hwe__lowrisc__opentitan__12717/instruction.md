## Description
The bug is in the SPI Device IP's command-upload path in flash/passthrough mode. Software uses the uploaded command FIFO to identify flash transactions that are forwarded through the SPI device, so the uploaded opcode must correspond to the transaction that software is about to process.

## Expected Behavior
In flash/passthrough mode, when software observes that the upload command FIFO is non-empty and reads `UPLOAD_CMDFIFO`, the opcode returned by that register must match the newly completed uploaded flash transaction. In particular, after software has already consumed an uploaded opcode-only erase command such as Chip Erase, a later uploaded Page Program transaction must be reported as Page Program (`0x02`), not as an empty or stale previous opcode.

## Actual Behavior
After an uploaded opcode-only erase command has been handled, a subsequent uploaded Page Program transaction can be reported through `UPLOAD_CMDFIFO` with an incorrect opcode instead of `0x02`. The value seen by software may be stale from earlier traffic, causing software to misidentify the Page Program transaction.

## Trigger Condition
The failure occurs in the SPI Device IP flash/passthrough upload path when command upload is enabled, software handles an uploaded opcode-only erase command, the flash is then polled with Read Status until the BUSY bit clears, and a Page Program command is issued afterward.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
