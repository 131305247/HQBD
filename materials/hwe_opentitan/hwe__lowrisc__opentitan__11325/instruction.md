## Description
OpenTitan's RISC-V Debug Module (`rv_dm`) does not correctly support byte-sized System Bus Access (SBA) transactions issued through the Debug Module Interface (DMI). In the System Bus Access Control and Status (`SBCS`) register, the `SBACCESS` field is supposed to let a debugger select the access size for an SBA transaction, but in the current design that field is effectively forced back to the default 32-bit setting.

## Expected Behavior
After a debugger programs `SBCS.SBACCESS` for an 8-bit SBA transfer on a 32-bit system bus, the next SBA write must be issued as a byte transaction rather than a 32-bit word transaction. For example, an 8-bit write to address `0x1` must enable only byte lane 1, and the written byte must be aligned to that lane on the bus write data.

## Actual Behavior
The current `rv_dm` implementation behaves as if `SBCS.SBACCESS` were stuck at 32-bit access width. As a result, a debugger cannot trigger a true 8-bit SBA write: a write to address `0x1` behaves like a 32-bit access instead of a byte-lane-1 transaction.

## Affected Function
This bug is in the `rv_dm` IP, specifically the `SBCS` control path and the SBA request path that converts DMI-programmed debug transactions into system-bus writes.

## Trigger Condition
The bug appears when a debugger uses DMI to request an 8-bit SBA write on a 32-bit bus, especially when the target address is not word-aligned, such as address `0x1` within a 32-bit word.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
