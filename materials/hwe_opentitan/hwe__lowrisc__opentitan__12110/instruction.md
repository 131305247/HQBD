## Description
The Flash Controller (`flash_ctrl`) exposes flash memory through a host direct-access TL-UL (TileLink Uncached Lightweight) interface, separate from its control and status register interface. On that host direct-access path, command-integrity errors from the embedded-flash SRAM adapter are not connected to the controller's fatal fault reporting.

## Expected Behavior
If a TL-UL request on the flash host direct-access interface arrives with invalid command integrity bits, `flash_ctrl` must treat it as the same standard fatal integrity fault used for other Flash Controller TL-UL command-integrity failures. The error must be reported through the controller's normal standard fault and alert path rather than being ignored.

## Actual Behavior
When invalid command integrity is detected on the host direct-access path, the error is dropped before it reaches the Flash Controller's fatal fault handling. As a result, the integrity violation on that path is not reported as a fatal standard fault.

## Affected Function
The affected logic is the Flash Controller host direct-access memory interface, specifically the command-integrity reporting path from the embedded-flash TL-UL/SRAM adapter into `flash_ctrl`'s standard fatal fault reporting.

## Trigger Condition
The bug is triggered when a bus master accesses the flash memory window through the host direct-access TL-UL interface, rather than through the control and status register interface, and the TL-UL command carries invalid integrity bits.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
