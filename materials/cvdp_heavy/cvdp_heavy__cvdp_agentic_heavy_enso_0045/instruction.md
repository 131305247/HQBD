A submodule verification was executed for the `rate_limiter` module using the testbench located in `/code/hardware/tests/`, and the behavior was not as expected. 

In tests `3` and `4`, the testbench raised an error:
    - In test `3`, both `conf_rl_valid` and `conf_rl_data.enable` were set to 1 for 1 cycle, then set them to 0, and the numerator was slightly smaller than the denominator. The test was active for 15 cycles. This raised errors in both `in_pkt_ready` and `out_pkt_ready` signals.
    - In test `4`, with `conf_rl_valid` at 0 and `conf_rl_data.enable` at 1, the previous values of numerator and denominator should remain unchanged in the RTL. During the 15 cycles of the test, 4 errors were reported, 3 in `in_pkt_ready` and 1 in `out_pkt_valid`.

Fix the required RTL files without changing the testbench files so that the tests that validate the `rate_limiter` module do not raise errors.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
