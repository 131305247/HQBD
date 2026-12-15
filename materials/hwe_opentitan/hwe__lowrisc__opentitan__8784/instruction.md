## Description
`tlul_adapter_sram`, the TileLink Uncached Lightweight (TL-UL) SRAM adapter used by SRAM-backed IP such as `sram_ctrl`, can return an inconsistent upstream response for partial writes when byte access and response integrity generation are enabled. For a TL-UL `PutPartialData` request, `tlul_sram_byte` performs an internal full-word read-modify-write sequence, but the integrity bits on the write acknowledgement seen by the upstream host can be derived from internal response metadata instead of from the final host-visible response.

## Affected Function
The affected logic is the partial-write response path in `tlul_adapter_sram`, specifically the interaction between `tlul_sram_byte` and TL-UL response integrity generation for sub-word writes.

## Trigger Conditions
The bug is triggered by a sub-word `PutPartialData` request, such as a byte write with a partial byte mask, when `ByteAccess` is enabled and `EnableRspIntgGen` is enabled in `tlul_adapter_sram`.

## Expected Behavior
A partial write must return a single upstream TL-UL `AccessAck` that describes the original request, not the internal full-word read used during the read-modify-write sequence. In particular, the response `d_size` must match the original partial-write size, and the response integrity bits must be generated from that final host-visible acknowledgement.

## Actual Behavior
In the buggy implementation, the host-visible acknowledgement for a partial write can carry response integrity bits derived from the internal full-word response rather than from the final upstream acknowledgement. This can make a byte write return a byte-sized acknowledgement whose TL-UL response integrity check fails even though the write itself completed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
