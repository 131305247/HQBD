Modify the existing SystemVerilog testbench to include checker generation logic for verifying the functionality of the `fsm_seq_detector` module. The testbench already contains stimulus generation logic to drive the input signals. The modified testbench should incorporate a checker logic to validate the `fsm_seq_detector` module against the given design specification.


### **Design Specification:**
The `fsm_seq_detector` module is a finite state machine (FSM) that detects the 10110001 sequence in a continuous 1-bit input stream (`seq_in`). The module has the following inputs and outputs:
- **Inputs:**
  - `clk_in`: Positive edge-triggered clock signal.
  - `rst_in`: Active HIGH asynchronous reset signal.
  - `seq_in`: Continuous 1-bit sequence input.
- **Outputs:**
  - `seq_detected`: A 1-bit signal that goes HIGH for one clock cycle when the sequence `10110001` is detected.

The FSM has eight states (`S0` to `S7`) and transitions based on the input `seq_in`. The sequence detection is overlapping, meaning the sequence can start before the previous sequence ends.

### **Testbench Requirements:**
1. **Testbench Components:**
   - **Input Signals:** Drive `clk_in`, `rst_in`, and `seq_in` with various test cases.
   - **Output Validation:** Monitor and validate the `seq_detected` output against expected behavior.
   - **Checker Generator:** Implement a checker logic to verify the correctness of `seq_detected` based on the input `seq_in`.

2. **Checker Logic:**
   - Implement a shift register to track the last 8 bits of `seq_in`.
   - Compare the shift register value with the target sequence `10110001`.
   - If the shift register matches the target sequence, ensure `seq_detected` is HIGH for one clock cycle.
   - If the shift register does not match the target sequence, ensure `seq_detected` remains LOW.
   - Log errors if the outputs do not match the expected behavior.
   - Print success messages for passing test cases.

3. **Functionality:**
   - Test the following scenarios:
     - **Full Sequence Test:** Verify detection of the sequence `10110001` in a long input stream.
     - **Sequence at End:** Verify detection when the sequence appears at the end of the input stream.
     - **Sequence at Start:** Verify detection when the sequence appears at the start of the input stream.
     - **Sequence in Middle:** Verify detection when the sequence appears in the middle of the input stream.
     - **Overlapping Sequences:** Verify detection of overlapping sequences.
   - Include edge cases such as:
     - Reset behavior.
     - Random input sequences.
     - Continuous input streams without the target sequence.

4. **Verification:**
   - Drive `seq_in` and monitor `seq_detected` using the checker logic.
   - Compare the actual `seq_detected` behavior with the expected behavior.
   - Log results (pass/fail) for each test case.

5. **Simulation:**
   - Display pass/fail results for each test case.
   - Complete the simulation once all test cases are verified.

### **Deliverables:**
Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `fsm_seq_detector` module. The testbench should include:
- A test sequence generator to create input patterns.
- A checker logic module to validate the outputs.
- Proper clock generation and reset handling.
- Logging of test results for each test case.

### **Example Test Cases:**
**1. Full Sequence Test:**
   - Input: A long sequence containing `10110001`.
   - Expected Output: `seq_detected` goes HIGH for one clock cycle when the sequence is detected.

**2. Sequence at End:**
   - Input: A sequence where `10110001` appears at the end.
   - Expected Output: `seq_detected` goes HIGH for one clock cycle at the end.

**3. Sequence at Start:**
   - Input: A sequence where `10110001` appears at the start.
   - Expected Output: `seq_detected` goes HIGH for one clock cycle at the start.

**4. Sequence in Middle:**
   - Input: A sequence where `10110001` appears in the middle.
   - Expected Output: `seq_detected` goes HIGH for one clock cycle in the middle.

**5. Overlapping Sequences:**
   - Input: A sequence with overlapping `10110001` patterns (e.g., `101100010110001`).
   - Expected Output: `seq_detected` goes HIGH for one clock cycle for each detected sequence.

### **Expected Output:**
- The testbench should:
  - Apply the input test cases one by one.
  - Display each test case's comparison results (pass/fail), including detailed information for debugging.
  - Complete the simulation once all test cases are verified.

---

### **Expected behavior for Checker Logic:**
1. **Shift Register Implementation:**
   - Use an 8-bit shift register to track the last 8 bits of `seq_in`.
   - Update the shift register on every clock cycle.

2. **Sequence Comparison:**
   - Compare the shift register value with the target sequence `10110001`.
   - If the shift register matches the target sequence, ensure `seq_detected` is HIGH for one clock cycle.
   - If the shift register does not match the target sequence, ensure `seq_detected` remains LOW.

3. **Error Logging:**
   - If `seq_detected` does not match the expected behavior, log an error with the following details:
     - Input sequence.
     - Expected `seq_detected` value.
     - Actual `seq_detected` value.

4. **Success Logging:**
   - For passing test cases, log a success message with the same details as above.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
