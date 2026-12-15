Modify the SystemVerilog testbench `tb_lfsr_8bit` to add the functionality of a checker to test the `lfsr_8bit` module. The testbench provided in the context already includes a stimulus generator for multiple test cases. The purpose of the testbench checker is to verify the functionality of the LFSR 8-bit module against the given design specification.
___

### **Design Specification**
The `lfsr_8bit` module implements an 8-bit Linear Feedback Shift Register (LFSR) with the following features:

**1. Random Bit Generation:**

   - The LFSR generates a pseudo-random sequence based on a Galois LFSR configuration.
   - Uses a primitive polynomial (x<sup>8</sup>+x<sup>6</sup>+x<sup>5</sup>+x+1)

**2. Configurable Behavior:**
   - The module supports two feedback operations:
     - `NOR` (Bias towards `0s`).
     - `NAND` (Bias towards `1s`).
   - Supports shift direction control:
     - `LSB to MSB` (`0`).  
     - `MSB to LSB` (`1`).
   - Includes weight control to define the number of bits affected by the feedback logic.
___
### Summary of Operations
**1. LFSR Update:**
   - The module shifts the LFSR state at every clock cycle.
   - Feedback bits are `XOR`ed to introduce randomness.
   - Additional logic is applied based on the `sel`, `dir`, and `weight` signals to control the LFSR output characteristics.

**2. Edge Cases:**
   - `lfsr_seed = 0` should produce an all-zero output unless influenced by feedback.
   - `lfsr_seed = 255` should cycle through a known LFSR sequence.
   - Cases with `weight = 0` (minimal impact) vs. `weight = 7` (maximum impact).
   - Alternating bit patterns (`8'b10101010`, `8'b01010101`).
   - Rapid changes in `sel` and `dir` settings.
   - Mid-operation reset should restore the LFSR to `lfsr_seed`.
   - Randomized `lfsr_seed` values should be compared with a reference model.
___
### Example Computation
   - For an LFSR initialized with `lfsr_seed = 8'b11001011` and `dir = 0`, `sel = 0`, `weight = 3'b010`:
    1. Shift operation: `lfsr_out` = `{lfsr_out[0], lfsr_out[7], q1, q2, lfsr_out[4], lfsr_out[3], lfsr_out[2], q3}`
    2. Expected new output (after logic adjustments): `lfsr_new = 8'b10110101` (example).

___
### Requirements
**1. Testbench Components**

  **Input Signals:**
   - `clock`: Clock signal for synchronous operation, design works on Positive edge of clock.
   - `reset`: Asynchronous active-low reset signal.
   - `lfsr_seed` [7:0]: 8-bit initial LFSR state.
   - `sel`: Selects NAND (1) or NOR (0) feedback logic.
   - `dir`: Defines shift direction (0: LSB to MSB, 1: MSB to LSB).
   - `weight` [2:0]: Defines the number of bits affected by feedback.
 
 **Output Validation:**
   - `lfsr_new` [7:0]: LFSR output from the DUT.
   - `lfsr_out` [7:0]: Internal LFSR state (for debugging).

**2. Validation Logic**
   - Implement a reference function (`lfsr_reference`) to compute the expected LFSR output for any given configuration.
   - The reference function should:
     - Apply the correct shift and feedback logic based on `sel`, `dir`, and `weight`.
     - Compare `lfsr_new` from the DUT against the expected output.
   - Log mismatches and error messages.

**3. Functionality Coverage**
  - The testbench must exhaustively test:
    - All shift and feedback configurations (`NOR/NAND`, `LSB/MSB`).
    - All weight values (`0–7`).
    -  LFSR seed values: `0`, `255`, random values.
    -  Boundary conditions:
       - Alternating patterns (`8'b10101010`, `8'b01010101`).
       - Rapid changes in `sel` and `dir`.
       - Mid-operation reset verification.
    - Randomized testing for better coverage.

**4. Verification Strategy**
   - Apply test vectors with various `lfsr_seed`, `sel`, `dir`, and `weight` values.
   - Compute the expected LFSR output using the reference function.
   - Compare expected vs. actual DUT outputs.
   - Print pass/fail messages for each test case.

**5. Simulation and Logging**
   - Display pass/fail results for each test.
   - Log input settings and the corresponding expected vs. actual LFSR outputs.
   - End simulation after all test cases execute.
___
### Expected Output
  - Pass/Fail messages for each test scenario.
  - Log of input settings (`lfsr_seed`, `dir`, `sel`, `weight`) and the corresponding expected vs. actual outputs.

___
### Deliverables
  - Provide a complete SystemVerilog testbench (`tb_lfsr_8bit.sv`) that meets all the above requirements.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
