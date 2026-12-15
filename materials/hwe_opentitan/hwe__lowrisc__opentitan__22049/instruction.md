## Description
The OpenTitan I2C IP mishandles an unexpected negative acknowledgment (NACK) in host mode when it is acting as a controller-transmitter in Byte-Formatted Programming Mode, where software queues host format commands in the format FIFO through FDATA entries. If the target acknowledges the address byte but then NACKs a transmitted data byte, the controller records the NACK but can still advance to the next queued format entry instead of pausing at the failed byte.

## Expected Behavior
After an unexpected NACK in this host-mode transmit path, the I2C controller must stop consuming additional FDATA / format FIFO entries and keep the active transaction paused until software clears the pending `nak` interrupt. While the NACK is pending, the controller must remain in an active host transaction rather than returning to host-idle state, and queued format entries must remain in the FIFO instead of being drained.

## Actual Behavior
The current implementation raises the `nak` interrupt but continues processing the queued transfer. In the reproduced case where the address phase is ACKed and the first queued data byte is NACKed, later queued bytes can still be consumed and the transfer can continue before software clears the interrupt.

## Affected Function
This affects the OpenTitan I2C IP's host-mode byte-formatting controller finite state machine (FSM), specifically the logic that handles ACK/NACK results after transmitting a byte and decides whether to pop the next format FIFO entry.

## Trigger Condition
The bug is triggered when the I2C block is operating in host mode as a controller-transmitter, software has queued multiple FDATA entries for a write transaction, the target acknowledges the address byte, and the target then NACKs the first queued data byte before software has cleared the pending NACK condition.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
