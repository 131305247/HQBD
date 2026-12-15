## Description
The ENTROPY_SRC (Entropy Source) IP mishandles hardware-pipeline backpressure after the health tests, specifically in the logic between the post-health-test FIFO(s) and the paths that feed the SHA3 conditioner, the Observe FIFO, and bypass mode. When the conditioner cannot accept data for a while, this part of the pipeline can drop post-health-test entropy or drive write-when-full behavior in downstream FIFOs. That breaks the assumptions used for conditioned seed generation and for exposing raw entropy to firmware for randomness validation.

## Expected Behavior
Backpressure from the conditioner must not cause the post-health-test portion of ENTROPY_SRC to lose track of which raw RNG samples have been health-tested and which samples contribute to a conditioned seed. Samples presented to the health-test path must remain aligned with the incoming RNG stream, no FIFO in this path should be written when it is full, each conditioned seed in Federal Information Processing Standards (FIPS) mode must still be assembled from one complete configured post-health-test window, and data exposed through the Observe FIFO for randomness validation must not silently become non-contiguous because another branch of the pipeline is stalled.

## Actual Behavior
Under sustained backpressure, especially at the highest supported entropy input rate, the post-health-test / preconditioner / observe / bypass portion of ENTROPY_SRC can lose entropy or hit write-when-full conditions. When that happens, the entropy stream seen by the health-test path can diverge from the incoming RNG stream, Observe FIFO output can stop representing a contiguous tested-entropy stream, and conditioned seed generation can become unreliable instead of continuing steadily.

## Trigger Conditions
This occurs when ENTROPY_SRC is driven at the maximum entropy rate while the SHA3 conditioner is temporarily stalled, especially when the Cryptographically Secure Random Number Generator (CSRNG) AES-halt handshake increases the conditioner-side latency and the design is simultaneously exercising FIPS seed generation, Observe FIFO reads, or bypass mode.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
