## Description
The TileLink Uncached Lightweight (TL-UL) `tlul_adapter_sram` module does not correctly enforce its configured `Outstanding` limit for read transactions. When the module is configured with `Outstanding=1`, a back-to-back TL-UL `Get` read sequence can lead to an assertion failure because the adapter accepts a second read request before the first read response has completed.

## Affected Function
The bug is in the `tlul_adapter_sram` logic that tracks outstanding TL-UL read requests and decides whether a new read request can be accepted while a previous read is still pending.

## Expected Behavior
If `tlul_adapter_sram` is configured with `Outstanding=1`, it must allow at most one in-flight read transaction. After one TL-UL `Get` request has been accepted, a second consecutive `Get` request must not be accepted until the first read response has been accepted on the TL-UL response channel.

## Actual Behavior
When two TL-UL `Get` requests arrive in consecutive cycles, the adapter can still accept the second read even though one read is already outstanding and the configured limit is 1. This mismatch between the configured limit and the actual accepted request depth can surface as assertion failures such as `rvalidHighWhenRspFifoFull`.

## Trigger Condition
The bug appears when `tlul_adapter_sram` is instantiated with `Outstanding=1`, two consecutive TL-UL `Get` read requests are issued, and the first read response is temporarily blocked on the TL-UL response path.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
