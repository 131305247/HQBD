Modify the existing SystemVerilog testbench to add the **checker generation** logic for verifying the functionality of the `encoder_64b66b` module. The testbench already contains a **stimulus_generator** to drive the input signals. The modified testbench should integrate a **checker_generator** module to validate the `encoder_64b66b` module against the given design specification.

### **Design Specification:**
The `encoder_64b66b` module encodes 64-bit input data (`encoder_data_in`) and 8-bit control input (`encoder_control_in`) into a 66-bit output (`encoder_data_out`). The encoding rules are as follows:
- If `encoder_control_in` is `8'b00000000`, the output is a data block with a sync word of `2'b01` followed by the 64-bit input data.
- If `encoder_control_in` is not `8'b00000000`, the output is a control block with a sync word of `2'b10` followed by `64'b0`.

### **Testbench Requirements:**
1. **Testbench Components:**
   - **Input Signals:** Drive `clk_in`, `rst_in`, `encoder_data_in`, and `encoder_control_in` with various test cases.
   - **Output Validation:** Monitor and validate the `encoder_data_out` output against expected behavior.
   - **Checker Generator:** Implement a `checker_generator` module to verify the correctness of `encoder_data_out` based on the input `encoder_data_in` and `encoder_control_in`.

2. **Checker Logic:**
   - Implement reference logic in the `checker_generator` module to calculate the expected `encoder_data_out` for a given `encoder_data_in` and `encoder_control_in`.
   - Compare the DUT output (`encoder_data_out`) with the calculated expected output.
   - Log errors if the outputs do not match.
   - Print success messages for passing test cases.

3. **Functionality:**
   - Test all combinations of `encoder_data_in` and `encoder_control_in`, including edge cases such as:
     - All zeros and all ones for `encoder_data_in`.
     - All control characters for `encoder_control_in`.
     - Random data and control inputs.
   - Include a reset test to ensure proper initialization.

4. **Verification:**
   - Drive `encoder_data_in` and `encoder_control_in` and monitor `encoder_data_out` using the `checker_generator`.
   - Compare the actual `encoder_data_out` behavior with the expected behavior.
   - Log results (pass/fail) for each test case.

5. **Simulation:**
   - Display pass/fail results for each test case.
   - Complete the simulation once all test cases are verified.

### **Deliverables:**
Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `encoder_64b66b` module. The testbench should include:
- A `stimulus_generator` module to generate test cases.
- A `checker_generator` module to validate the outputs.
- Proper clock generation and reset handling.
- Logging of test results for each test case.

### **Example Test Cases:**
**1. Data Encoding:**
   - `encoder_data_in = 64'hA5A5A5A5A5A5A5A5`, `encoder_control_in = 8'b00000000`.
   - Expected Output: `encoder_data_out = {2'b01, 64'hA5A5A5A5A5A5A5A5}`.

**2. Control Encoding:**
   - `encoder_data_in = 64'hFFFFFFFFFFFFFFFF`, `encoder_control_in = 8'b11111111`.
   - Expected Output: `encoder_data_out = {2'b10, 64'b0}`.

**3. Edge Cases:**
   - `encoder_data_in = 64'h0000000000000000`, `encoder_control_in = 8'b00000000`.
   - `encoder_data_in = 64'hFFFFFFFFFFFFFFFF`, `encoder_control_in = 8'b00000000`.
   - `encoder_data_in = 64'hAAAAAAAAAAAAAAAA`, `encoder_control_in = 8'b00000000`.
   - `encoder_data_in = 64'h5555555555555555`, `encoder_control_in = 8'b00000000`.

**4. Randomized Test:**
   - Random `encoder_data_in` and `encoder_control_in` values for 1000 iterations.

**5. Reset Test:**
   - Apply reset and verify initialization of outputs.

### **Expected Output:**
- The testbench should:
  - Apply the input test cases one by one.
  - Display the comparison results (pass/fail) for each test case.
  - Complete the simulation once all test cases are verified.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
