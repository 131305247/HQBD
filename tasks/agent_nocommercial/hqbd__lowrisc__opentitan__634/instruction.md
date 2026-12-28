## Description
`prim_packer` is an OpenTitan primitive that packs masked input data into fixed-width output words and connects them with valid/ready handshakes on both its input and output sides. Its backpressure handling is incorrect when a single accepted input transfer already fills one complete output word while the downstream side is stalled.

## Expected Behavior
If an accepted input transfer causes `prim_packer` to buffer at least one complete `OutW`-bit output word, `valid_o` must assert and remain asserted until the downstream side accepts that word with `ready_i`. While that full output word is pending and `ready_i` is low, `ready_o` must deassert so the upstream side cannot send another input transfer, unless the pending output word is accepted in the same cycle.

This must also hold when one input transfer alone provides the full output word, for example when `InW == OutW` and `mask_i` selects the entire input word.

## Actual Behavior
In the current implementation, when `ready_i` is low and one accepted input transfer already provides a full output word, `prim_packer` can behave as though no complete output word is pending on the following cycle. `valid_o` can drop even though a complete output word is already buffered, and `ready_o` can remain asserted instead of applying backpressure.

## Trigger Condition
The bug is triggered when the downstream interface is stalled (`ready_i` low) at the same time that an accepted input transfer makes the buffered data reach or exceed one full `OutW`-bit output word. A minimal case is `InW == OutW`, `valid_i` asserted for one input transfer, `mask_i` all ones, and `ready_i` held low until the pending output word is accepted.

## Affected Function
The affected logic is the `prim_packer` primitive's output-valid generation and upstream-ready/backpressure behavior when a complete packed output word has been buffered but has not yet been acknowledged by the downstream interface.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
