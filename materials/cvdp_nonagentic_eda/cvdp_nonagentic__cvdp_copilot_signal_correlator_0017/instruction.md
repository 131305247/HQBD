Modify the SystemVerilog testbench **`tb_signal_correlator`** to add a checker that verifies the functionality of the **`signal_correlator`** module. The testbench already includes a stimulus generator for multiple test cases. The checker should compare the **`correlation_output`** against the expected correlation result based on the number of matching bits between **`input_signal`** and **`reference_signal`**, ensuring the correctness of the design. Flag any mismatches using `$display` statements.

---

#### Design Specifications:
- **Inputs**:
  - `clk`: RTL module operates based on the positive edge of this clock signal.
  - `reset`: Async posedge Active-high reset signal initializing the outputs to zero.
  - `input_signal[7:0]`: 8-bit signal to be correlated.
  - `reference_signal[7:0]`: 8-bit signal used as the reference for correlation.
  
- **Output**:
  - `correlation_output[3:0]`: 4-bit value representing the number of matching bits between `input_signal` and `reference_signal`.

#### Functional Requirements:
1. On reset, `correlation_output` is initialized to `4'b0000`.
2. For each clock cycle:
   - Matching bits between `input_signal` and `reference_signal` are calculated using a bitwise AND operation.
   - The count of matching bits is assigned to `correlation_output` on the rising edge of the clock.

---

#### Testbench Checker Specification

#### 1. Components
- **Clock Signal**: Generate a clock signal (`clk`) with a **10 ns period**.
- **Reset Signal**: Include a reset signal (`reset`) to initialize the module.
- **Input Signal Drivers**: Provide specific test patterns for `input_signal` and `reference_signal`.
- **Output Validation**: Monitor and validate the `correlation_output` against expected results.

#### 2. Validation Logic
- Implement a **checker function** to calculate the expected `correlation_output` for given `input_signal` and `reference_signal`.
- Compare the module's `correlation_output` with the calculated expected value.

#### 3. Test Scenarios
- **Basic Functionality**:
  - Test the correlation between typical input patterns, such as:
    - `input_signal = 8'b11111111`, `reference_signal = 8'b11111111`
      - Expected Output: `correlation_output = 4'b1000`
    - `input_signal = 8'b11110000`, `reference_signal = 8'b11111111`
      - Expected Output: `correlation_output = 4'b0100`

- **Edge Cases**:
  - Verify scenarios where no bits match:
    - `input_signal = 8'b00000000`, `reference_signal = 8'b11111111`
      - Expected Output: `correlation_output = 4'b0000`
  - Verify single-bit matches:
    - `input_signal = 8'b10000000`, `reference_signal = 8'b10000001`
      - Expected Output: `correlation_output = 4'b0001`

- **Reset Behavior**:
  - Validate that `correlation_output` initializes to `4'b0000` when `reset` is asserted.

- **Randomized Testing**:
  - Generate random inputs for `input_signal` and `reference_signal` over multiple clock cycles and validate the output.

#### 4. Verification Tasks
- Create a **task** to:
  1. Apply a specific test vector to `input_signal` and `reference_signal`.
  2. Calculate the expected `correlation_output` using a validation function.
  3. Compare the actual `correlation_output` with the expected result.
  4. Log pass/fail results for each test case.

#### 5. Simulation
- The testbench checker should:
  1. Apply the input test cases one by one.
  2. Validate the outputs against the expected results.
  3. Log a success or failure message for each test case.
  4. Conclude the simulation after all test cases are verified.

---

#### Expected Output
1. The checker should:
   - Log the results for all test cases (pass/fail).
   - Ensure that `correlation_output` is correct for all specified scenarios.
   - Conclude the simulation once all test cases are validated.
2. Example Log Output:
   ```
   Starting Simulation
   Test Passed: Input 11110000, Reference 11111111. Output 4
   Test Failed: Input 00000000, Reference 11111111. Expected 0, got 1
   Simulation Complete
   ```

---

#### Deliverables
Provide a **Verilog testbench checker** implementation that:
1. Test all specified scenarios for the `signal_correlator` module.
2. Includes a validation function to calculate expected outputs.
3. Logs detailed pass/fail results for all test cases.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
