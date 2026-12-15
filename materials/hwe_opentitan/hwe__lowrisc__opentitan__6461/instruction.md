## Description
The OpenTitan Entropy Source (`entropy_src`) IP does not correctly handle its conditioned-entropy path when its final output FIFO (`esfinal`) is full. On this path, health-tested entropy passes through a 64-bit packer FIFO and then into the SHA3 conditioning block before reaching `esfinal`. In normal conditioning mode (not bypass mode), if `esfinal` is already full, the design can still advance a new word from the 64-bit packer FIFO into the SHA3 conditioner and start a new SHA3 operation.

## Expected Behavior
While `esfinal` is full, the conditioned path must stop at the 64-bit packer FIFO. New health-tested entropy must be dropped at that boundary instead of entering the SHA3 conditioner, and the SHA3 block must remain idle. Concretely, the path must not push a new word from the 64-bit packer FIFO into the conditioner and must not start SHA3 processing while `esfinal` remains full.

## Actual Behavior
When `esfinal` is full, the design can still forward a word from the 64-bit packer FIFO into the conditioner path and assert the start of SHA3 processing even though the final output FIFO has no space.

## Affected Function
This affects the Entropy Source (`entropy_src`) conditioned-entropy pipeline, specifically the boundary between the 64-bit packer FIFO, the SHA3 conditioner, and the final output FIFO (`esfinal`).

## Trigger Condition
The bug is triggered in normal conditioning mode when `esfinal` is full and the conditioned path otherwise has a word ready to move from the 64-bit packer FIFO into the SHA3 conditioner.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
