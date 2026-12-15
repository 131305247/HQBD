Create a **SystemVerilog testbench checker** with detailed stimulus to test using checker and to validate the Verilog module named `reverse_bits` that reverses the bit order of a 32-bit input.  The testbench should ensure:

- Comprehensive **input stimulus** generation covering all possible cases.
- **Checker generation** of the reverse_bits output.

---
## 1. Instantiation

Name the instance of the RTL as **dut**.


## 2. **RTL Inputs - Outputs and Functional behaviour**

### 2.1 Inputs
- **`input [31:0] num_in`**  
  A 32-bit unsigned integer whose bits need to be reversed.

### 2.2 Outputs
- **`output [31:0] num_out`**  
  The result of reversing all 32 bits of `num_in`. Bit 0 of `num_in` becomes bit 31 of `num_out`, bit 1 of `num_in` becomes bit 30 of `num_out`, etc.

---

### 2.3. Behavioral Explanation
- **Reversal Logic**:  
  If `num_in` is `32'babcdefgh_ijklmnop_qrstuvwx_yzABCDEF` (where each letter represents a single bit), then `num_out` should be `32'bFEDCBAzy_xwvutsrq_ponmlkji_hgfedcba`.

- **Combinational Module**:  
  The design is purely combinational—no clocks, resets, or sequential logic elements are used.

- **Valid Inputs Only**:  
  The module is designed to handle valid 32-bit binary inputs (no `x` or `z` states).

---

## 4. Stimulus and checker generation

### 4.1 Stimulus Generation
1. **Directed (Static) Test Vectors**  
   - **All Zeroes**: `32'b00000000000000000000000000000000`  
     - Expected output: `32'b00000000000000000000000000000000`
   - **All Ones**: `32'b11111111111111111111111111111111`  
     - Expected output: `32'b11111111111111111111111111111111`
   - **Single Bit Set (LSB)**: `32'b00000000000000000000000000000001`  
     - Expected output: `32'b10000000000000000000000000000000`
   - **Single Bit Set (MSB)**: `32'b10000000000000000000000000000000`  
     - Expected output: `32'b00000000000000000000000000000001`
   - **Alternating Pattern**: `32'b10101010101010101010101010101010`  
     - Expected output: `32'b01010101010101010101010101010101`
   - **Reverse Alternating Pattern**: `32'b01010101010101010101010101010101`  
     - Expected output: `32'b10101010101010101010101010101010`


## 5. Constraints and Edge Cases
- **No Clock/Reset**:  
  The design is purely combinational, so ensure the test bench does not require a clock or reset for correct operation.
- **Undefined Inputs**:  
  The test bench will not apply `x` or `z` states to `num_in`.

## 6. Simulation
- Reset the dut and initialize inputs.
- Apply the test cases sequentially.
- Log errors if any discrepancies are found between dut outputs and the model using `$error`.

## 7. Deliverables
Provide the complete SystemVerilog testbench code with:
1. dut instantiation.
2. Implement a behavioral model to replicate the expected functionality.
3. Test scenarios validating the dut against the expected behavior.
4. Compare the outputs from the DUT with the model using checkers
5. Log messages indicating pass/fail status for each test case.




## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
