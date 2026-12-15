## Description
The OpenTitan I2C controller IP has a host-mode repeated-START timing bug. Software issues host transfers through the format FIFO (FMT FIFO), the queue used to send host-side transfer commands, and a repeated START is requested by queuing a new entry with the START flag while the current transaction is still active. In this situation, the host controller can leave the current SCL-low phase early and jump directly into repeated-START generation.

## Expected Behavior
When a repeated START is requested during an active host transaction, the controller must complete the current programmed SCL low phase before beginning the repeated-START sequence. The low pulse immediately before the repeated START must not be shorter than the configured low-period timing (`TIMING0.TLOW`); the controller should follow the normal clock sequence instead of truncating that pulse.

## Actual Behavior
Instead, the controller can cut the low SCL pulse short and begin the repeated START early. This changes the bus waveform seen by the target and can cause write-transaction mismatches in verification. In the failing regression that opened the issue, `TLOW` was programmed to `0xC`, but the low period before the repeated START lasted only 9 cycles.

## Affected Function
This affects the OpenTitan I2C IP host-mode controller state machine, specifically repeated-START handling for commands taken from the format FIFO (FMT FIFO).

## Trigger Condition
The bug is triggered when software queues another START instead of a STOP while a host-mode transfer is already in progress, producing a repeated START between back-to-back transfers.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
