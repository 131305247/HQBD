Create a **SystemVerilog testbench checker** with detailed stimulus to test using checker and to validate the `binary_to_one_hot_decoder_sequential` module by applying exhaustive test scenarios and verifying the correctness of its **one-hot encoded** output. The testbench should ensure:

- Comprehensive **input stimulus** generation covering all possible cases.
- **Checker generation** of the one-hot output.

---
## **Instantiation**
Name the instance of the RTL as `dut`.

## **RTL Parameter Inputs - Outputs and Functional behaviour**

### Module Parameters  
1. **`BINARY_WIDTH`**: Specifies the bit width of the binary input `i_binary_in`. This parameter determines the maximum binary value that can be decoded. Default: `BINARY_WIDTH=5`.  
2. **`OUTPUT_WIDTH`**: Defines the width of the output `o_one_hot_out`, which should have `2^BINARY_WIDTH` bits if fully utilized. However, `OUTPUT_WIDTH` can be set independently to limit the number of one-hot output bits. Default: `OUTPUT_WIDTH=32`.

### Inputs and Outputs  
- **Inputs**:  
  - `i_binary_in` (`BINARY_WIDTH` bits) — Binary input signal.  
    - Represents a binary-encoded value up to `2^BINARY_WIDTH - 1`.  
    - Example: For `BINARY_WIDTH = 5`, `i_binary_in` can range from `5'd0` to `5'd31`.  
    - The input is sampled on the rising edge of `i_clk`.  
  - `i_clk` (`1-bit`) — Clock signal (active on the rising edge).  
  - `i_rstb` (`1-bit`)— Asynchronous reset signal (active low).

- **Output**:  
  - `o_one_hot_out` (`OUTPUT_WIDTH` bits) — One-hot encoded output signal from a sequential register of `OUTPUT_WIDTH` bits to hold state.  
    - A one-hot encoded output where only the bit at index `i_binary_in` is set to `1`, with all other bits set to `0`.  
    - Example: If `i_binary_in = 5'd3` and `OUTPUT_WIDTH = 32`, `o_one_hot_out` should output `00000000000000000000000000001000` on the next rising edge of `i_clk`.  

### Behavioral Definition  
- The module samples the input `i_binary_in` on the rising edge of `i_clk`.  
- The output `o_one_hot_out` is updated on the same rising edge of `i_clk`.  
- When `i_rstb` is asserted low, `o_one_hot_out` should asynchronously reset to all zeros.  

### Constraints and Edge Cases  
1. **Parameter Constraints**:  
   - Ensure that `BINARY_WIDTH` and `OUTPUT_WIDTH` are set such that `OUTPUT_WIDTH` is large enough to represent all values up to `2^BINARY_WIDTH - 1`.  
   - Ensure i_binary_in is always less than 2^BINARY_WIDTH, as determined by the BINARY_WIDTH parameter. Inputs violating this constraint are considered invalid.  
2. **Reset Behavior**: Confirm that when `i_rstb` is asserted low, the output `o_one_hot_out` resets to all zeros.  


## Stimulus and checker Generation

1. **Reset Tests**
   - **Asynchronous Reset**: Drive `i_rstb` low at various clock phases; confirm `o_one_hot_out` is forced to zero.  
   - **Reset Release**: Deassert `i_rstb` and verify the output updates correctly on the next rising clock edge.

2. **Exhaustive Input Coverage**
   - **Full Range**: Cycle through all valid binary values (`0` to `2^BINARY_WIDTH - 1`) in sequential and random orders.  
   - **Transitions**: Immediately switch between extreme values (e.g., `0 ↔ 31`) to check correct output responses.

3. **Edge and Corner Cases**
   - **Minimum & Maximum Inputs**: Specifically test `0` and `2^BINARY_WIDTH - 1`; confirm correct one-hot bit positions.  
   - **Mid-Range**: Include representative middle values (e.g., 7, 15, 16) to ensure all bits toggle.


## Simulation
- Reset the dut and initialize inputs.
- Apply the test cases sequentially.
- Log errors if any discrepancies are found between dut outputs and the model using `$error`.

## Deliverables
Provide the complete SystemVerilog testbench code with:
1. dut instantiation.
2. Implement a behavioral model to replicate the expected functionality.
3. Test scenarios validating the dut against the expected behavior.
4. Compare the outputs from the DUT with the model using checkers
5. Log messages indicating pass/fail status for each test case.
---

 

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
