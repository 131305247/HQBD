In the matrix_multiplier module, identify the always block from the code that implements the binary reduction tree in the accumulation stage as describe in the specification section given below. Provide that answer only in a single RTL block.

The snippet of the documentation:
   - In the **accumulation stage**, the module uses a binary reduction tree to accumulate the unsigned products across multiple cycles (over `$clog2(COL_A)` clock cycles) to obtain the final values for each element in `matrix_c`.