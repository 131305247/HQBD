## Description
OpenTitan's SPI_HOST (Serial Peripheral Interface host controller) mishandles write-command handshaking when the transmit (TX) path stalls at the start of a segment. If software submits a write segment and the transmit side cannot supply the first byte, the SPI_HOST finite-state machine enters a TX stall but can still expose its internal command handshake as ready.

## Expected Behavior
When a write segment is stalled waiting for transmit data, the command must remain pending and SPI_HOST must apply backpressure until the stall is resolved. In particular, while the transmit-stall output (`tx_stall_o`) is asserted for that write command, the internal command-ready output (`command_ready_o`) must stay low so the command is not treated as accepted during the stall.

## Actual Behavior
A write command can encounter a transmit stall and still see the internal command-ready handshake behave as though the SPI_HOST FSM is ready. That allows the command to be treated as accepted even though the write segment has not started making forward progress, which can leave a basic SPI write transaction stuck without beginning on the bus.

## Affected Function
The affected block is the SPI_HOST transmit-side finite-state machine, specifically the logic that combines TX-stall detection with the command ready/accept handshake for write segments.

## Trigger Condition
The failure occurs when SPI_HOST receives a write-enabled command at the same time the transmit path cannot provide the first byte of the segment, causing a TX stall immediately as the command reaches the FSM.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
