## Description
The OpenTitan I2C host controller can generate a spurious pulse on the serial clock line (SCL) immediately after a target device returns an acknowledge bit (ACK) for a transmitted byte. This happens in the transmit path when one format FIFO entry has just completed, the transfer is not ending, and another format FIFO entry is already queued for the same ongoing transaction.

## Expected Behavior
In I2C host mode, once a transmitted byte has been ACKed and the next format FIFO entry is ready to continue the transfer, the controller must keep SCL low while it pops that next entry and moves directly into the next byte transfer. It must not temporarily return to an idle bus state or generate an extra SCL high pulse between consecutive queued bytes.

## Actual Behavior
After the target ACK, the host-side state machine briefly transitions as though it were going idle while popping the next format FIFO entry. That momentarily releases SCL high, producing a visible glitch before the next byte starts.

## Affected Function
This affects the OpenTitan I2C IP host-mode transmit state machine, specifically the logic that handles format FIFO continuation after the ACK phase of a transmitted byte.

## Trigger Condition
The bug is triggered in host mode during a multi-byte write-style transaction when a byte has just been transmitted and ACKed by the target, the transfer is supposed to continue rather than terminate with STOP, and another format FIFO entry is already queued. A representative case is a START plus device address followed immediately by additional queued bytes in the same transfer.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
