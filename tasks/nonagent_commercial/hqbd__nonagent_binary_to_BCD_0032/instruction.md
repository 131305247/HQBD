Modify the SystemVerilog testbench `tb_binary_to_bcd.sv` to integrate the functionality of a checker to verify the `binary_to_bcd` module. The testbench provided in the context already includes a stimulus generator for various test cases. The purpose of the testbench checker is to validate the correctness of the Binary-to-BCD conversion by comparing the DUT output `bcd_out` against a reference function implementing the Double Dabble algorithm and flagging any mismatches.
___
### Design Specification

The `binary_to_bcd` module converts an 8-bit binary input (`binary_in`) into a 12-bit BCD (Binary-Coded Decimal) output (`bcd_out`) using the Double Dabble algorithm. The module processes the binary input bit by bit, shifting and adjusting the BCD digits to ensure accurate decimal representation.

___
### Summary of Operations
##
**1. Binary-to-BCD Conversion Using Double Dabble Algorithm:**

  - The binary input is shifted into a 20-bit shift register (`8-bit binary + 12-bit BCD` storage).
  - Before each shift, each BCD digit is checked; if ≥ 5, +3 is added to ensure valid decimal representation.
  - After 8 iterations (one per binary bit), the upper 12 bits of the shift register hold the final BCD output.
  
**2. Edge Cases:**
  - `binary_in = 0` should produce a BCD output of `000000000000`.
  - `binary_in = 255` (max 8-bit value) should produce BCD output of `001001010101` (255 in decimal).
  - Binary values near BCD transition points (`4`, `5`, `9`, `10`, `99`, `100`, `199`) should be validated for proper digit adjustments.
  - Randomized binary inputs should be tested against a reference function.
___
### Example Computation

1. For `binary_in = 45` (00101101 in binary):
    - Expected BCD Output (`bcd_out`) = `000001000101` (45 in BCD).
2. For `binary_in = 99` (01100011 in binary):
    - Expected BCD Output (`bcd_out`) = `000010011001` (99 in BCD).
3. For `binary_in = 255` (11111111 in binary):
    - Expected BCD Output (`bcd_out`) = `001001010101` (255 in BCD).
___
### Requirements

### 1. Testbench Components
  - Input Signals:
      - `binary_in` (7:0): A 8-bit binary input to be converted.
  - Output Validation:
      - `bcd_out` (11:0): A 12-bit computed BCD output from the DUT.

### 2. Validation Logic
  - Implement a reference function (`binary_to_bcd_ref`) to compute the expected BCD output for any given binary input using the Double Dabble algorithm.
  - Compare the DUT output (`bcd_out`) with the expected output.
  - Flag mismatches and log error messages.

### 3. Functionality
  - Exhaustively test values covering:
    - All BCD transition points (`5`, `10`, `99`, `100`, etc.).
    - Maximum binary value (`255`).
    - Random binary values (`0–255`).
  - Ensure each BCD digit stays within `0 to 9`.

### 4. Verification
  - Apply test vectors with various binary inputs (`binary_in`).
  - Compute the expected BCD output.
  - Compare expected vs. actual DUT outputs.
  - Print pass/fail messages for each test.

### 5. Simulation
  - Display pass/fail results for each test.
  - Log input settings (`binary_in`) and the corresponding expected vs. actual BCD outputs.
  - End the simulation after verifying all test vectors.
___

### Expected Output:
  - Pass/Fail messages for each test scenario.
  - Log of input values and corresponding BCD outputs.
___ 
### Deliverables
  - Provide a complete SystemVerilog testbench (`tb_binary_to_bcd.sv`) that meets all the above requirements.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
