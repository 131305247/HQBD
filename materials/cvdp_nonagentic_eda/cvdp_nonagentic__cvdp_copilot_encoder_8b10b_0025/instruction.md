Modify the existing SystemVerilog testbench to include **checker generation logic** for verifying the functionality of the `encoder_8b10b` module. The testbench already contains a **stimulus generator** logic to drive the input signals. The modified testbench should integrate a **checker generator** logic to validate the `encoder_8b10b` module against the given design specification.

---

### **Design Specification:**

An 8b10b encoder is a digital circuit that converts an 8-bit word into a 10-bit encoded codeword, used in telecommunications to maintain Digital Control (DC) balance (equal number of 1s and 0s) and provide error detection capabilities. The encoder supports both **control synbols** and **data symbols** encoding.

#### **Functionality**:
1. **Control and Data Symbol Encoding**:
   - When `control_in` is HIGH: Encode `encoder_in` as a control character based on predefined control symbols and update the running disparity for control encoding.
   - When `control_in` is LOW: Encode `encoder_in` as a data symbol based on the 8b/10b data encoding scheme. Use `disparity_data_in` to run disparity tracking and generate a valid 10-bit encoded data symbol while updating the running disparity.

2. **Latency**:
   - Ensure the module introduces a single clock cycle latency for control or data symbol encoding.

3. **Control Encoding Compatibility**:
   - Maintain compatibility with existing control symbol encoding implementation.
   - Use modular components to handle control and data symbol encoding separately for maintainability.

Below are the 5b/6b and 3b/4b encoding tables used for encoding data symbols in the design.

### **5b/6b Encoding Table**

The lower 5 bits of the 8-bit input are mapped to 6 bits based on the current running disparity (`RD`).

| Input 5-bit(LSB) | RD = 0 | RD = 1  |
|------------------|--------|---------|
| 00000            | 100111 | 011000  |
| 00001            | 011101 | 100010  |
| 00010            | 101101 | 010010  |
| 00011            | 110001 | 110001  |
| 00100            | 110101 | 001010  |
| 00101            | 101001 | 101001  |
| 00110            | 011001 | 011001  |
| 00111            | 111000 | 000111  |
| 01000            | 111001 | 000110  |
| 01001            | 100101 | 100101  |
| 01010            | 010101 | 010101  |
| 01011            | 110100 | 110100  |
| 01100            | 001101 | 001101  |
| 01101            | 101100 | 101100  |
| 01110            | 011100 | 011100  |
| 01111            | 010111 | 101000  |
| 10000            | 011011 | 100100  |
| 10001            | 100011 | 100011  |
| 10010            | 010011 | 010011  |
| 10011            | 110010 | 110010  |
| 10100            | 001011 | 001011  |
| 10101            | 101010 | 101010  |
| 10110            | 011010 | 011010  |
| 10111            | 111010 | 000101  |
| 11000            | 110011 | 001100  |
| 11001            | 100110 | 100110  |
| 11010            | 010110 | 010110  |
| 11011            | 110110 | 001001  |
| 11100            | 001110 | 001110  |
| 11101            | 101110 | 010001  |
| 11110            | 011110 | 100001  |
| 11111            | 101011 | 010100  |


### **3b/4b Encoding Table**

The upper 3 bits of the 8-bit input are mapped to 4 bits based on the current running disparity (`RD`).

| Input (MSB) | RD = 0  | RD = 1  |
|-------------|---------|---------|
| 000         | 0100    | 1011    |
| 001         | 1001    | 1001    |
| 010         | 0101    | 0101    |
| 011         | 0011    | 1100    |
| 100         | 0010    | 1101    |
| 101         | 1010    | 1010    |
| 110         | 0110    | 0110    |
| 111         | 1110    | 0001    |


---

### **Testbench Requirements:**

1. **Testbench Components:**
   - **Input Signals:** Drive `clk_in`, `reset_in`, `control_in`, `encoder_in`, and `disparity_data_in` with various test cases.
   - **Output Validation:** Monitor and validate the `encoder_out` and `disparity_out` outputs against expected behavior.
   - **Checker Generator:** Implement a checker logic to verify the correctness of the outputs based on the input `encoder_in` and `control_in`.

2. **Checker Logic:**
   - Implement reference logic to calculate the expected `encoder_out` and `disparity_out` for given `encoder_in` and `control_in`.
   - Compare the UUT outputs (`encoder_out` and `disparity_out`) with the calculated expected outputs.
   - Log errors if the outputs do not match the expected behavior.
   - Print success messages for passing test cases.

3. **Functionality:**
   - Test the following scenarios:
     - **Data Symbols:** Verify encoding of valid data inputs.
     - **Control Symbols:** Verify encoding of valid control symbol inputs.
     - **Reset Behavior:** Verify the behavior of the encoder during and after reset.
     - **Running Disparity:** Verify the correct update of the running disparity.
     - **Continuous Input Streams:** Test continuous input streams with mixed data and control symbols.
     - **Random Input Sequences:** Test random input sequences to ensure robustness.

4. **Verification:**
   - Drive `encoder_in` and `control_in` and monitor the outputs using the checker logic.
   - Compare the actual outputs with the expected outputs.
   - Log results (pass/fail) for each test case.

5. **Simulation:**
   - Display pass/fail results for each test case.
   - Complete the simulation once all test cases are verified.

---

### **Deliverables:**

Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `encoder_8b10b` module. The testbench should include:
- A test sequence generator to create input patterns.
- A checker logic module to validate the outputs.
- Proper clock generation and reset handling.
- Logging of test results for each test case.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
