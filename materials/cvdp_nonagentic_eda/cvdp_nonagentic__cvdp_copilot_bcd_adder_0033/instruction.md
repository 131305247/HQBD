Modify the SystemVerilog testbench `tb_multi_digit_bcd_add_sub` to add the functionality of a checker to test the `multi_digit_bcd_add_sub` module. The testbench already includes a stimulus generator for various test cases. The purpose of the testbench checker is to verify the functionality of the `multi_digit_bcd_add_sub` module against the given design specification. The checker should assess the module’s performance across different scenarios, including simple additions and subtractions, operations resulting in carry or borrow, and edge cases involving zero and maximum BCD values.

## Design Specification
The `multi_digit_bcd_add_sub` module is responsible for performing addition and subtraction on multi-digit BCD numbers. It takes two N-digit BCD numbers as inputs and produces a BCD-corrected sum or difference along with a carry/borrow signal.

#### Parameters:
- **N**: Defines the number of BCD digits to process, with a default value of 4. This must be a positive integer greater than or equal to 1.

#### Inputs

- `A [4*N-1:0]`: N-digit BCD input representing the first operand.
- `B [4*N-1:0]`: N-digit BCD input representing the second operand.
- `add_sub`: Single-bit input that determines the operation (1 for addition, 0 for subtraction).

#### Outputs

- `result [4*N-1:0]`: N-digit BCD-corrected sum or difference.
- `carry_borrow`: Single-bit output indicating a carry-out in addition or borrow-in subtraction.

## Checker Requirements 

### Implementation of a Verification Task

- A dedicated checker is included in the testbench to verify whether the outputs from the multi_digit_bcd_add_sub module match the expected results. 
- It compares the computed BCD result and the carry/borrow flag against the expected values.

### Expected Result Calculation

#### Addition
- When performing addition, the inputs are first converted into integer values. 
- The sum is then computed, and if it exceeds the maximum value that can be represented in BCD, a carry-out is expected. The final result is converted back into BCD format before comparison.

#### Subtraction
- When performing subtraction, the difference is calculated. If the result is negative, an adjustment is made to simulate a borrow condition. 
- If the result is valid without requiring an adjustment, the borrow flag is set accordingly. The final value is then converted back into BCD format for verification.

### Verification of Computed vs. Expected Output

The computed BCD output from the DUT and the carry/borrow flag are checked against the expected values.

- If both match, the test case is considered passed, and a success message is displayed.
- If there is a mismatch, the test case is marked as failed, and an error message is logged, showing the expected and actual values.

### Tracking Test Statistics

- A counter keeps track of the total number of test cases executed. A separate counter records the number of passed tests and another for failed tests to help in test coverage analysis.

### Logging and Reporting

For every test case, the results are printed to the log.

- If the test passes, a message confirms that the expected and actual results match.
- If the test fails, a message highlights the discrepancy, showing both the expected and actual values for debugging.


## Deliverables

### 1. Complete SystemVerilog Testbench Code

- **DUT Instantiation:** Correct parameterization and signal connections.
- **Test Scenarios:** Comprehensive test cases covering all functional aspects and edge cases.
- **Checkers and Assertions:** Implement assertion-based verification to automatically check DUT outputs against expected values.
- **Waveform and Log Files:** Generate waveform files (.vcd) for post-simulation analysis.
- **Summary Reporting:** Print a summary of all tests, including the number of tests passed and failed.

### 2. Example Outputs

- For each test case, the testbench should:
  - **Verify Functionality:** Confirm that `result` and `carry_borrow` are as expected based on inputs and operation.
  - **Log Results:** Display `[PASS]` or `[FAIL]` messages for each assertion, providing detailed information on failures, including expected and actual signal values.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
