Modify the existing pipelined  `matrix_multiplier` module in **SystemVerilog** to reduce its output latency. The current design has a latency of `COL_A + 2` clock cycles from `valid_in` to `valid_out`. The objective is to reduce this latency to `$clog2(COL_A) + 2` cycles by using a binary reduction tree for the accumulation stage. Modified design should maintain the structure and operation of the original pipelined `matrix multiplier`.

---

**Modification Requirements:**

**Task Details:**

1. **Binary Reduction Tree in Accumulation Stage:**
   - Replace the sequential accumulation method with a binary reduction tree. This structure will reduce the depth of accumulation to `$clog2(COL_A)` cycles.
   - **Binary Reduction Tree Explanation**:
     - In a binary reduction tree, pairs of partial sums are added together in parallel, reducing the total number of sums by half in each clock cycle. This process repeats until only a single sum remains for each output matrix element.
     - For example, if there are 8 partial sums, they would be reduced as follows:
       - In the first cycle, add pairs (4 additions in parallel).
       - In the next cycle, add the results of the previous additions (2 additions in parallel).
       - In the final cycle, add the last two results to get a single accumulated sum.
     - This approach minimizes the number of cycles needed, completing in `$clog2(COL_A)` cycles instead of `COL_A`.
   - **Use local parameters**:
     - `MODIFIED_COL_A`: Defines the nearest power of two greater than or equal to `COL_A`, which enables a balanced reduction tree.
       - This value is used to size the `mult_stage` register and to accommodate a balanced binary reduction tree.
       - This value is merely used for padding and alignment.
     - `HALF_MODIFIED_COL_A`: Half the values of `MODIFIED_COL_A`, representing the first level of the binary reduction tree.
       - This value is used to size the `add_stage` register.
       - This value determines the first level of the binary reduction tree, where partial sums are accumulated in pairs, and in each clock cycle, the number of active partial sums is halved.
   - **Implementation**:
     - In the first clock cycle of accumulation, add pairs of values from `mult_stage` and store the results in `add_stage`.
     - Continue reducing by half in each successive clock cycle until a single sum for each output matrix element is reached in `$clog2(COL_A)` cycles.

2. **Pipeline and Valid Signal Adjustments:**
   - Adjust the valid signal propagation (`valid_out_reg`) to align with the new `$clog2(COL_A) + 2` latency. This ensures `valid_out` is asserted in sync with the valid data in `matrix_c` at the end of the accumulation stage.
   - Ensure that `valid_out` becomes high precisely `$clog2(COL_A) + 2` cycles after `valid_in` is asserted.

3. **Handling Zero-Width Vectors:**
   - **Edge Case for `COL_A = 1`**: This edge case should be handled explicitly to prevent the generation of zero-width vectors, which can cause synthesis errors.
     - **Conditional Generation**: Use conditional generation to bypass the binary reduction tree when `COL_A = 1`, assigning results directly from `mult_stage` to `matrix_c`.

4. **Reset Behavior:**
   - The active-high synchronous reset (`srst`) should clear all registers, including `valid_out_reg`, `mult_stage`, `add_stage`, and `matrix_c`, to zero on the next rising clock edge when `srst` is asserted.
   - It is critical that the entire `mult_stage` register is reset, including any extra columns used for padding (as determined by `MODIFIED_COL_A`).

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
