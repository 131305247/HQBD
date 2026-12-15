## Description
The SRAM Controller (`sram_ctrl`) can leave its memory TileLink Uncached Lightweight (TL-UL) interface stuck when a global life cycle (LC) escalation overlaps with a partial SRAM write. In `sram_ctrl`, a partial write such as a byte write is handled as an internal read-modify-write (RMW) sequence, so a TL-UL request may already be accepted while its internal writeback is still pending.

## Expected Behavior
Once `sram_ctrl` has accepted a memory TL-UL request, LC escalation must not leave that request permanently outstanding. If escalation occurs while a partial write's internal RMW sequence is still in progress, the controller must still return a TL-UL completion response for that already accepted request. Requests that arrive only after escalation has taken effect may be blocked or may return an error response, but previously accepted requests must not hang.

## Actual Behavior
If global LC escalation arrives while `sram_ctrl` is in the middle of the internal RMW sequence for a previously accepted partial write, the request can stall and never produce a TL-UL response. The memory TL-UL interface remains stuck with an outstanding transaction.

## Affected Function
The affected logic is the `sram_ctrl` memory datapath that handles partial-write RMW operations together with LC escalation handling on the memory TL-UL interface.

## Trigger Condition
The bug is triggered when a global LC escalation request overlaps with a previously accepted partial SRAM write, such as a byte write, whose internal RMW writeback has not yet completed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
