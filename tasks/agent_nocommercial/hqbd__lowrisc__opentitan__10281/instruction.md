## Description
The Entropy Source (`entropy_src`) IP contains a bucket health test in the `entropy_src_bucket_ht` submodule. For each observation window, this test builds a histogram of random number generator (RNG) symbols and reports a failure when any histogram bin exceeds the programmed threshold.

## Trigger Condition
The bug occurs when the symbol that first pushes a histogram bin above the threshold is also the final valid symbol of the observation window. One concrete case is a 4-bit symbol stream in which the value `0xf` appears 11 times in a single window while the threshold is 10.

## Expected Behavior
When an observation window closes, the bucket health test must evaluate the completed histogram for that window, including the last valid symbol. If any bin count is greater than the threshold, `test_fail_pulse_o` must assert for that window, and `test_cnt_o` must report the completed window's peak bin count.

## Actual Behavior
In the failing case above, the completed histogram and `test_cnt_o` reflect the final count of 11, but `test_fail_pulse_o` does not assert when the window ends. As a result, a bucket-test failure that occurs on the last sample of the window is missed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
