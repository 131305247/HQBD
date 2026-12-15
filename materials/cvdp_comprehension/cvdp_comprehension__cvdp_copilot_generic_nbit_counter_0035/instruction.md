From the given `generic_counter` module, identify the block of RTL code where the counter stops incrementing and resets to `0` when the counter is operating in the mode of `mode_in` = 3'b010. Specifically, locate the code section that implements the comparison between the counter value and the `ref_modulo` value, and reset the counter if they are equal, as described below. 

   - The counter increments its value until it equals `ref_modulo`.
   - When `count == ref_modulo`, the counter resets to `0` on the next clock cycle.
   
Provide the response only in a single code block.