Modify the existing SystemVerilog testbench to include checker generation logic for verifying the functionality of the `decoder_64b66b` module. The testbench already contains a `stimulus_generator` to drive the input signals. The modified testbench should integrate a `checker_generator` module to validate the `decoder_64b66b` module against the given design specification.

### **Design Specification:**
The `decoder_64b66b` module decodes 66-bit encoded input data (`decoder_data_in`) into 64-bit output data (`decoder_data_out`) and 8-bit control output (`decoder_control_out`). The module supports two modes of operation based on the sync header:
1. **Data-only mode (`2'b01`):** The input is treated as data, and the output is the 64-bit data portion of the input.
2. **Control-only mode (`2'b10`):** The input is treated as control, and the type field and the predefined control characters determine the output.

The module also handles error detection:
- **`sync_error`:** Asserted when the sync header is invalid (`2'b00` or `2'b11`).
- **`decoder_error_out`:** Asserted when the type field is invalid or the decoded data does not match the expected pattern.

### **Sync Header Definition**  

The **sync header** (`sync_header`) is the first 2 bits of `decoder_data_in` and determines the mode of operation:  

| **Sync Header** | **Mode**                             |
|-----------------|--------------------------------------|
| `2'b01`         | **Data-only mode**                   |
| `2'b10`         | **Control-only mode**                |
| `2'b00`         | **Invalid sync header** (sync error) |
| `2'b11`         | **Invalid sync header** (sync error) |

### **Control Characters**

   - The module uses specific control characters to represent special signals in the decoded data. These control characters are defined as follows:

| **Control Character** | **Value** |
|-----------------------|-----------|
| `/I/` (Idle)          | `0x07`    |
| `/S/` (Start of Frame)| `0xFB`    |
| `/T/` (End of Frame)  | `0xFD`    |
| `/E/` (Error)         | `0xFE`    |
| `/Q/` (Ordered Set)   | `0x9C`    |

   - These control characters are inserted into the decoded data output based on the type field and sync header.

### **Type Field Definition**  

The **type field** (`type_field`) is the next 8 bits of `decoder_data_in`, which determines the control output and how the data is decoded.  

|**Type Field**| **decoder_control_out**  | **decoder_data_out**              |
|--------------|--------------------------|-----------------------------------|
| `0x1E`       | `8'b11111111`            | `{E7, E6, E5, E4, E3, E2, E1, E0}`|
| `0x33`       | `8'b00011111`            | `{D6, D5, D4, S4, I3, I2, I1, I0}`|
| `0x78`       | `8'b00000001`            | `{D6, D5, D4, D3, D2, D1, D0, S0}`|
| `0x87`       | `8'b11111110`            | `{I7, I6, I5, I4, I3, I2, I1, T0}`|
| `0x99`       | `8'b11111110`            | `{I7, I6, I5, I4, I3, I2, T1, D0}`|
| `0xAA`       | `8'b11111100`            | `{I7, I6, I5, I4, I3, T2, D1, D0}`|
| `0xB4`       | `8'b11111000`            | `{I7, I6, I5, I4, T3, D2, D1, D0}`|
| `0xCC`       | `8'b11110000`            | `{I7, I6, I5, T4, D3, D2, D1, D0}`|
| `0xD2`       | `8'b11100000`            | `{I7, I6, T5, D4, D3, D2, D1, D0}`|
| `0xE1`       | `8'b11000000`            | `{I7, T6, D5, D4, D3, D2, D1, D0}`|
| `0xFF`       | `8'b10000000`            | `{T7, D6, D5, D4, D3, D2, D1, D0}`|

### **Testbench Requirements:**
1. **Testbench Components:**
   - **Input Signals:** Drive `clk_in`, `rst_in`, `decoder_data_valid_in`, and `decoder_data_in` with various test cases.
   - **Output Validation:** Monitor and validate the `decoder_data_out`, `decoder_control_out`, `sync_error`, and `decoder_error_out` outputs against expected behavior.
   - **Stimulus Generator:** Implement a stimulus generation logic to drive various test vectors to the UUT.
   - **Checker Generator:** Implement a checker logic to verify the correctness of the outputs based on the input `decoder_data_in`.

2. **Checker Logic:**
   - Implement reference logic to calculate the expected `decoder_data_out` and `decoder_control_out` for a given `decoder_data_in`.
   - Compare the DUT outputs (`decoder_data_out`, `decoder_control_out`, `sync_error`, and `decoder_error_out`) with the calculated expected outputs.
   - Log errors if the outputs do not match the expected behavior.
   - Print success messages for passing test cases.

3. **Functionality:**
   - Test the following scenarios:
     - **Data-only mode:** Verify decoding of valid data inputs.
     - **Control-only mode:** Verify decoding of valid control inputs with various type fields.
     - **Invalid sync header:** Verify detection of invalid sync headers (`2'b00` or `2'b11`).
     - **Invalid type field:** Verify detection of invalid type fields in control-only mode.
     - **Invalid data patterns:** Verify detection of invalid data patterns in control-only mode.
   - Include edge cases such as:
     - Reset behavior.
     - Continuous input streams with mixed data and control modes.
     - Random input sequences.

4. **Verification:**
   - Drive `decoder_data_in` and monitor the outputs using the checker logic.
   - Compare the actual outputs with the expected outputs.
   - Log results (pass/fail) for each test case.

5. **Simulation:**
   - Display pass/fail results for each test case.
   - Complete the simulation once all test cases are verified.

### **Deliverables:**
Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `decoder_64b66b` module. The testbench should include:
- A test sequence generator to create input patterns.
- A checker logic module to validate the outputs.
- Proper clock generation and reset handling.
- Logging of test results for each test case.

### **Example Test Cases:**
**1. Data-only mode:**
   - Input: `decoder_data_in = {2'b01, 64'hA5A5A5A5A5A5A5A5}`.
   - Expected Output: `decoder_data_out = 64'hA5A5A5A5A5A5A5A5`, `decoder_control_out = 8'b0`, `sync_error = 0`, `decoder_error_out = 0`.

**2. Control-only mode (valid type field):**
   - Input: `decoder_data_in = {2'b10, 8'h1E, 56'h1E1E1E1E1E1E1E1E}`.
   - Expected Output: `decoder_data_out = {8{8'hFE}}`, `decoder_control_out = 8'b11111111`, `sync_error = 0`, `decoder_error_out = 0`.

**3. Invalid sync header:**
   - Input: `decoder_data_in = {2'b00, 64'h1E3456789ABCDEF0}`.
   - Expected Output: `sync_error = 1`, `decoder_error_out = 0`.

**4. Invalid type field:**
   - Input: `decoder_data_in = {2'b10, 8'h77, 56'h3C78F1E3C78F1E3C}`.
   - Expected Output: `decoder_error_out = 1`.

**5. Invalid data pattern:**
   - Input: `decoder_data_in = {2'b10, 8'h1E, 56'h123456789ABCDEF0}`.
   - Expected Output: `decoder_error_out = 1`.

### **Expected Output:**
- The testbench should:
  - Apply the input test cases one by one.
  - Display each test case's comparison results (pass/fail), including detailed information for debugging.
  - Complete the simulation once all test cases are verified.

---

### **Expected Behavior for Checker Logic:**
1. **Reference Logic Implementation:**
   - Use the sync header and type field to determine the expected `decoder_data_out` and `decoder_control_out`.
   - For invalid sync headers or type fields, ensure the appropriate error flags (`sync_error` and `decoder_error_out`) are asserted.

2. **Error Logging:**
   - If the outputs do not match the expected behavior, log an error with the following details:
     - Input values (`decoder_data_in`).
     - Expected outputs (`decoder_data_out`, `decoder_control_out`, `sync_error`, `decoder_error_out`).
     - Actual outputs.

3. **Success Logging:**
   - For passing test cases, log a success message with the same details as above.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
