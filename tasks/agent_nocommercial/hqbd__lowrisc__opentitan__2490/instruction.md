## Description
`prim_arbiter_tree` is OpenTitan's N:1 round-robin arbiter primitive. It accepts a request vector `req_i` from multiple requesters and selects one requester to forward to a single downstream sink, whose ability to accept a transfer is indicated by `ready_i`. The bug is in this primitive's round-robin grant selection when only a subset of request ports is active.

## Expected Behavior
If some requesters keep their `req_i` bits asserted continuously until they are granted and `ready_i` stays asserted, the arbiter must rotate grants only across those active requesters. With three active requesters on a 4-port arbiter (`req_i = 4'b0111`) immediately after reset and with `ready_i = 1`, the granted index should repeat `0, 1, 2, 0, 1, 2, ...`. More generally, when exactly N requesters remain continuously asserted and the sink is continuously ready, each of those N requesters must be granted exactly once within every N-cycle observation window.

## Actual Behavior
`prim_arbiter_tree` can violate that round-robin fairness when not all request ports are active. Instead of serving each continuously asserted active requester once before revisiting any of them, the arbiter can favor some active inputs and revisit them early. In the 4-port case with `req_i = 4'b0111` and `ready_i` held high, the arbiter does not maintain the expected `0, 1, 2` rotation.

## Trigger Condition
The issue is triggered in `prim_arbiter_tree` when fewer than all arbiter inputs are active, the active requests stay asserted until granted, and the downstream sink remains ready. Sparse request vectors such as `req_i = 4'b0111` on a 4-port instance are sufficient to expose the incorrect arbitration behavior.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
