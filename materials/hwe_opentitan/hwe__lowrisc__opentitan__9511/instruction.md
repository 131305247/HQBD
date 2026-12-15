## Description
The Flash Controller (`flash_ctrl`) software read FIFO (`rd_fifo`) window on its TL-UL (TileLink Uncached Lightweight) bus interface does not correctly handle reads issued when no software flash read operation is active and no unread data is pending. In that state, a software-initiated bus read can remain outstanding instead of completing.

## Expected Behavior
A read from the `rd_fifo` window when read operations are disabled, when a software flash read operation has already finished, or when no unread data remains must complete as a TL-UL error response to the initiating bus requester. The access must not stall or hang the bus.

## Actual Behavior
A read to `rd_fifo` in the no-active-read / no-pending-data state can back-pressure the requester indefinitely, so the transaction appears to hang instead of returning an error.

## Affected Function
The affected logic is the `flash_ctrl` IP block's software-visible `rd_fifo` path, specifically the TL-UL completion and error-response behavior for that read window.

## Trigger Condition
This bug is triggered by any software read from `rd_fifo` when there is no active software flash read operation and no pending unread data. One way to reach this state is to perform an extra `rd_fifo` read after software has already consumed the configured number of words for the operation.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
