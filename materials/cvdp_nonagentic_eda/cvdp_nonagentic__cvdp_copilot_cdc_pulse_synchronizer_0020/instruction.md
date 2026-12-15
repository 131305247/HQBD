Modify the existing SystemVerilog testbench to add the **checker generation** logic for verifying the functionality of the `cdc_pulse_synchronizer` module. The testbench already contains a **stimulus_generator** to drive the input signals. The modified testbench should integrate a **stimulus_checker** module to validate the `cdc_pulse_synchronizer` module against the given design specification.

### **Design Specification:**
The `cdc_pulse_synchronizer` module synchronizes a pulse from a source clock domain (`src_clock`) to a destination clock domain (`des_clock`). The module uses a toggle-based synchronization mechanism to ensure proper pulse transfer across clock domains.

### **Testbench Requirements:**
1. **Testbench Components:**
   - **Input Signals:** Drive `src_clock`, `des_clock`, `rst_in`, and `src_pulse` with various test cases.
   - **Output Validation:** Monitor and validate the `des_pulse` output against expected behavior.
   - **Checker Generator:** Implement a `stimulus_checker` module to verify the correctness of `des_pulse` based on the input `src_pulse` and clock domains.

2. **Checker Logic:**
   - Implement a task in the `stimulus_checker` module to monitor `des_pulse` after each `src_pulse` is applied.
   - Ensure that `des_pulse` is asserted within five `des_clock` cycles after `src_pulse` is applied.
   - Log errors if `des_pulse` is not received within the expected time frame.
   - Print success messages for passing test cases.

3. **Functionality:**
   - Test all combinations of `src_clock` and `des_clock` frequencies, including edge cases such as:
     - Same frequency, same phase.
     - Same frequency, different phase.
     - Source clock faster than destination clock.
     - Destination clock faster than source clock.
     - Random clock frequencies.
   - Include a reset test to ensure proper initialization.

4. **Verification:**
   - Drive `src_pulse` and monitor `des_pulse` using the `stimulus_checker`.
   - Compare the actual `des_pulse` behavior with the expected behavior.
   - Log results (pass/fail) for each test case.

5. **Simulation:**
   - Display pass/fail results for each test case.
   - Complete the simulation once all test cases are verified.

### **Deliverables:**
Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `cdc_pulse_synchronizer` module. The testbench should include:
- A `stimulus_generator` module to generate test cases.
- A `stimulus_checker` module to validate the outputs.
- Proper clock generation and reset handling.
- Logging of test results for each test case.

### **Example Test Cases:**
1. `src_clock = 100 MHz`, `des_clock = 100 MHz` (same phase).
2. `src_clock = 100 MHz`, `des_clock = 50 MHz` (source faster than destination).
3. `src_clock = 50 MHz`, `des_clock = 100 MHz` (destination faster than source).
4. `src_clock = 100 MHz`, `des_clock = 100 MHz` (different phase).
5. Random clock frequencies and reset scenarios.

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
