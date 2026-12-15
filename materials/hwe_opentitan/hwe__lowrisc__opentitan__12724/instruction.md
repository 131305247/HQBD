## Description
In the OpenTitan SPI Device IP's flash Passthrough mode, where selected SPI flash commands are forwarded to flash but also uploaded to software, the command upload path does not always preserve transaction boundaries. After software consumes one uploaded command, later bus activity can leave the upload notification associated with the old transaction instead of the next completed uploaded transaction.

## Expected Behavior
Each uploaded SPI flash transaction must be reported exactly once after chip-select (CSb) is deasserted for that transaction. Once software reads an opcode from `UPLOAD_CMDFIFO` and clears the corresponding `upload_cmdfifo_not_empty` interrupt, later non-uploaded transactions such as `READ_STATUS` must not re-assert that interrupt or expose a stale command entry. When the next uploaded transaction completes, software must receive a new `upload_cmdfifo_not_empty` event, and reading `UPLOAD_CMDFIFO` must return the opcode for that new transaction.

## Actual Behavior
If software first consumes an uploaded opcode-only command such as `CHIP_ERASE`, intervening hardware-handled `READ_STATUS` transactions can leave the upload indication tied to the earlier command. The next wait for `upload_cmdfifo_not_empty` may therefore wake on a stale event, and reading `UPLOAD_CMDFIFO` can return `0x00` or the previous opcode instead of the opcode for the next uploaded command. In a later uploaded `PAGE_PROGRAM` transaction, software can therefore miss the new upload or read the stale erase opcode rather than `PAGE_PROGRAM`.

## Affected Function
The affected logic is the SPI Device IP flash command upload path in Passthrough mode, specifically the software-visible command reporting mechanism through `UPLOAD_CMDFIFO` and `upload_cmdfifo_not_empty`.

## Trigger Condition
This occurs when an uploaded command that ends after the opcode phase, such as `CHIP_ERASE`, is followed by one or more non-uploaded `READ_STATUS` polling transactions, and then another uploaded command such as `PAGE_PROGRAM`. The failure depends on software having already read the earlier uploaded command and cleared its interrupt before the later uploaded command arrives.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
