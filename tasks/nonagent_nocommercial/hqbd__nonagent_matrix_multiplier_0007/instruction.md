Modify the existing combinational matrix multiplier, named `matrix_multiplier`, to a multi-cycle sequential design using **SystemVerilog**. In the original combinational design, the output is updated instantly when input matrices are provided. The required modification should introduce sequential stages, distributing the computation across multiple clock cycles, resulting in a total latency of **`COL_A + 2` clock cycles**. This approach is required to improve timing performance and manage larger matrices. 

---

**Conversion Requirements:**
 
**Task Details:**

1. **Computational Stages:**
   - Implement three stages in the design: multiplication, accumulation, and output.
   - In the **multiplication stage**, compute the unsigned products of all corresponding elements from `matrix_a` and `matrix_b` in 1 clock cycle. These results should be stored in intermediate registers. 
   - In the **accumulation stage**, add the unsigned products across multiple cycles (over `COL_A` clock cycles) to get the final values for each element in `matrix_c`.
   - In the **output stage**, register the accumulated result and output it, in 1 clock cycle.
   - Ensure that the output matrix `matrix_c` is valid after **`COL_A + 2` clock cycles**.

2. **Valid Signal Propagation:**
   - The valid signal `valid_in` needs to be propagated through the computational stages to ensure that `valid_out` is asserted at the end of the calculation, after **`COL_A + 2` clock cycles**. Assume that the `valid_in` will be high for 1 clock cycle for a valid input matrix combination.
   - Implement a shift register to match the latency.

3. **Reset Behavior:**
   - When the synchronous reset (`srst`) is asserted, all registers (including intermediate multiplication and accumulation registers) and the outputs should be reset to their initial state 0 on the next rising clock edge.

---
**New interface:**

**Inputs:**
- **clk:** Clock signal used to synchronize the computational stages.
- **srst:** Active-high synchronous reset. When high, it clears the internal registers and outputs.
- **valid_in:** Active high signal indicating that the input matrices are valid and ready to be processed. 
- **matrix_a[(ROW_A x COL_A x INPUT_DATA_WIDTH) -1 :0]:** Flattened input matrix A, containing unsigned elements.
- **matrix_b[(ROW_B x COL_B x INPUT_DATA_WIDTH) -1 :0]:** Flattened input matrix B, containing unsigned elements.

**Outputs:**
- **valid_out:** Active high signal indicating that the output matrix is valid and ready.
- **matrix_c[(ROW_A x COL_B x OUTPUT_DATA_WIDTH) -1 :0]:** Flattened output matrix C, containing unsigned elements, with the final results of the matrix multiplication. The output should be updated along with `valid_out` assertion.

**Timing and Synchronization:**
- **Clock Signal:** All p stages (multiplication, accumulation, and output) should be synchronized to the rising edge of the clock (`clk`).
- **Latency:** The total latency from `valid_in` to `valid_out` should be **`COL_A + 2` cycles** .

**Constraints:**
- **Input Control:** New inputs will only be applied from the next cycle following the assertion of `valid_out`, signaling that the module is ready for a new calculation.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
