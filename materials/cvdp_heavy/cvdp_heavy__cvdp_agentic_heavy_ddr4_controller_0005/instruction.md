The module defined in the RTL file `lfsr_gen.sv` is not exhibiting the expected behavior during testing. Specifically, the `rd_valid` signal appears to be active low rather than active high, and the `pattern_aux` register is inverted when `new_seed` is asserted. Additionally, the generated pattern is twice the expected value whenever a new seed is loaded. Please review this file and any related modules to verify their intended functionality, and update the implementation to ensure that the module behaves as expected under all operating conditions.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
