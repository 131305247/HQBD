Modify the existing SystemVerilog testbench to include checker generation logic for verifying the functionality of the `decoder_8b10b` module. The testbench already contains a `stimulus generator` logic to drive the input signals. The modified testbench should integrate a `checker generator` logic to validate the `decoder_8b10b` module against the given design specification.

---

### **Design Specification:**

The `decoder_8b10b` module decodes a 10-bit encoded input (`decoder_in`) into an 8-bit output (`decoder_out`). The module supports both control and data symbols and asserts `decoder_valid_out` when the decoded data is valid. The module also outputs a `control_out` signal to indicate whether the decoded symbol is a control symbol.

#### **Decoding Rules:**
1. **Control Symbols:**
   - Specific 10-bit patterns are mapped to predefined 8-bit control codes.
   - The module asserts `control_out` HIGH when a control symbol is decoded.

2. **Data Symbols:**
   - Valid 10-bit data patterns are decoded into 8-bit data values.
   - The module asserts `control_out` LOW for data symbols.

3. **Invalid Patterns:**
   - Any 10-bit pattern that does not match a valid control or data symbol is treated as an error, and the output is set to `8'h00`.

4. **Reset Behavior:**
   - On reset (`reset_in = 1`), the module clears all outputs and waits for valid input.

### Latency:

- Output latency is 1 clock cycle.

---

### Decoding Tables

#### **5b/6b Decoding Table**

The MSB 6-bit of the 10-bit input is mapped back to its corresponding 5-bit (`EDCBA`).

| Encoded 6-bit (abcdei)       | Decoded 5-bit (EDCBA) |
|------------------------------|-----------------------|
| 100111, 011000               | 00000                 |
| 011101, 100010               | 00001                 |
| 101101, 010010               | 00010                 |
| 110001                       | 00011                 |
| 110101, 001010               | 00100                 |
| 101001                       | 00101                 |
| 011001                       | 00110                 |
| 111000, 000111               | 00111                 |
| 111001, 000110               | 01000                 |
| 100101                       | 01001                 |
| 010101                       | 01010                 |
| 110100                       | 01011                 |
| 001101                       | 01100                 |
| 101100                       | 01101                 |
| 011100                       | 01110                 |
| 010111, 101000               | 01111                 |
| 011011, 100100               | 10000                 |
| 100011                       | 10001                 |
| 010011                       | 10010                 |
| 110010                       | 10011                 |
| 001011                       | 10100                 |
| 101010                       | 10101                 |
| 011010                       | 10110                 |
| 111010, 000101               | 10111                 |
| 110011, 001100               | 11000                 |
| 100110                       | 11001                 |
| 010110                       | 11010                 |
| 110110, 001001               | 11011                 |
| 001110                       | 11100                 |
| 101110, 010001               | 11101                 |
| 011110, 100001               | 11110                 |
| 101011, 010100               | 11111                 |

---

#### **3b/4b Decoding Table**

The LSB 4-bit of the 10-bit input is mapped back to its corresponding 3-bit (`HGF`).

| Encoded 4-bit (fghj)         | Decoded 3-bit (HGF) |
|------------------------------|---------------------|
| 0100, 1011                   | 000                 |
| 1001                         | 001                 |
| 0101                         | 010                 |
| 0011, 1100                   | 011                 |
| 0010, 1101                   | 100                 |
| 1010                         | 101                 |
| 0110                         | 110                 |
| 1110, 0001                   | 111                 |

---

### **Testbench Requirements:**

1. **Testbench Components:**
   - **Input Signals:** Drive `clk_in`, `reset_in`, `control_in`, `decoder_in`, and `decoder_valid_in` with various test cases.
   - **Output Validation:** Monitor and validate the `decoder_out`, `control_out`, and `decoder_valid_out` outputs against expected behavior.
   - **Checker Generator:** Implement a checker logic to verify the correctness of the outputs based on the input `decoder_in` and `control_in`.

2. **Checker Logic:**
   - Implement reference logic to calculate the expected `decoder_out` and `control_out` for given `decoder_in` and `control_in`.
   - Compare the UUT outputs (`decoder_out`, `control_out`, and `decoder_valid_out`) with the calculated expected outputs.
   - Log errors if the outputs do not match the expected behavior.
   - Print success messages for passing test cases.

3. **Functionality:**
   - Test the following scenarios:
     - **Control Symbols:** Verify decoding of valid control symbol inputs.
     - **Data Symbols:** Verify decoding of valid data symbol inputs.
     - **Invalid Patterns:** Verify decoding of invalid 10-bit patterns.
     - **Reset Behavior:** Verify the behavior of the decoder during and after reset.
     - **Continuous Input Streams:** Test continuous input streams with mixed control and data symbols.
     - **Random Input Sequences:** Test random input sequences to ensure robustness.

4. **Verification:**
   - Drive `decoder_in` and `control_in` and monitor the outputs using the checker logic.
   - Compare the actual outputs with the expected outputs.
   - Log results (pass/fail) for each test case.

5. **Simulation:**
   - Display pass/fail results for each test case.
   - Complete the simulation once all test cases are verified.

---

### **Deliverables:**

Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `decoder_8b10b` module. The testbench should include:
- A test sequence generation logic to create input patterns.
- A checker logic with expected output to validate the outputs.
- Proper clock generation and reset handling.
- Logging of test results for each test case.

---

### **Example Test Cases:**

**1. Control Symbol Test:**
   - Input: `decoder_in = 10'b0011110100`, `control_in = 1`.
   - Expected Output: `decoder_out = 8'h1C`, `control_out = 1`, `decoder_valid_out = 1`.

**2. Data Symbol Test:**
   - Input: `decoder_in = 10'b1001110100`, `control_in = 0`.
   - Expected Output: `decoder_out = 8'h00`, `control_out = 0`, `decoder_valid_out = 1`.

**3. Invalid Pattern Test:**
   - Input: `decoder_in = 10'b1111111111`, `control_in = 0`.
   - Expected Output: `decoder_out = 8'h00`, `control_out = 0`, `decoder_valid_out = 1`.

**4. Reset Behavior Test:**
   - Input: `reset_in = 1`.
   - Expected Output: `decoder_out = 8'h00`, `control_out = 0`, `decoder_valid_out = 0`.

---

### **Expected Output:**
- The testbench should:
  - Apply the input test cases one by one.
  - Display each test case's comparison results (pass/fail), including detailed information for debugging.
  - Complete the simulation once all test cases are verified.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
