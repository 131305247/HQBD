## Description
The Entropy Source (`entropy_src`) IP mishandles a firmware-override exception in its SHA3 conditioning path. In `entropy_insert` mode, software can inject words that are collected and processed by the SHA3 conditioner before a seed is sent to the final seed path. Software is required to keep `fw_ov_sha3_start` asserted until `fw_ov_wr_fifo_full` indicates that the last injected word has drained out of the write-side buffer and into the SHA3 input path. If software deasserts `fw_ov_sha3_start` too early, one injected word may still be in flight, which raises a recoverable alert and makes the next SHA3-conditioned outputs ambiguous.

## Expected Behavior
When that recoverable-alert condition occurs while the SHA3 conditioning path is active (that is, not in bypass mode), the `entropy_src` core must conservatively suppress the next two SHA3-conditioned outputs from being pushed into the final seed FIFO. This requirement applies even in the rare case where backpressure clears quickly enough that those outputs would have been valid, because the hardware cannot reliably distinguish that case from a genuinely corrupted digest. After those two candidate outputs are discarded, later SHA3-conditioned outputs should be forwarded normally.

## Actual Behavior
The recoverable alert is recorded, but the `entropy_src` core can still forward the next two SHA3-conditioned outputs into the final seed FIFO. In the common corruption case, the digest currently being completed can be missing one 64-bit input word and the following digest can incorrectly include that stray word, yet both outputs may still be treated as valid and forwarded.

## Affected Function
This affects the `entropy_src` core's firmware-override SHA3 conditioner output gating, specifically the logic that decides whether SHA3-conditioned outputs are allowed to enter the final seed FIFO after this firmware-override disable error.

## Trigger Condition
The bug is triggered in firmware override `entropy_insert` mode when the SHA3 conditioning path is enabled instead of bypass mode, and software deasserts `fw_ov_sha3_start` before `fw_ov_wr_fifo_full` indicates that the last injected word has drained into the SHA3 input path. Once that recoverable-alert condition occurs, the next two candidate SHA3-conditioned outputs are the outputs that must be suppressed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
