From the given `continuous_adder` module, Identify the block of the RTL code where the accumulator is reset to 0 whenever the sum crosses the threshold value as described below. 

- **Threshold check**: 
  - When the accumulated sum reaches or exceeds the `THRESHOLD_VALUE` (or drops below `-THRESHOLD_VALUE` for signed inputs), the current sum is output through `sum_out`, and the `sum_ready` signal is asserted.
  - The accumulator is then reset to 0, and the process continues.
  
Provide the response only in a single code block.