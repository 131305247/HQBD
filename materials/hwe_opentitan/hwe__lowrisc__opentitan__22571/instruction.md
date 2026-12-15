## Description
In the OpenTitan Flash Controller (`flash_ctrl`) physical read pipeline (`flash_phy_rd`), the FIFO that stores returned read data can become misaligned with the FIFO that stores the per-read mask used to descramble data from flash regions configured for scrambling. The affected functionality is the read pipeline's scrambler interface.

## Expected Behavior
Each flash read must remain paired with the mask generated for that same read until both are consumed together. If a read from a scrambled flash region returns an erased word with all bits set and therefore skips descrambling, any mask computation that was started for that read must still be drained together with that read's FIFO entry. A later read that does require descrambling must use only the mask generated for that later read.

## Actual Behavior
When mask computation completes later than the flash read path, the pipeline can consume the data entry for an erased scrambled read before the matching mask entry is available. That older mask entry remains in the mask FIFO and can then be used for the next scrambled read that does require descrambling, causing the later read to return incorrectly descrambled data.

## Trigger Condition
The bug is triggered when a read from a scrambled flash region returns an erased word, mask generation for that read is delayed by latency or backpressure in the shared scrambling logic, and a later scrambled read that is not erased reaches the descrambling stage before the older mask entry has been drained.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
