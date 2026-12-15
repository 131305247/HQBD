Modify the SystemVerilog testbench named `tb_bcd_adder`  to add the functionality of a checker to test the `bcd_adder` module. The testbench already includes a stimulus generator for various test cases. The purpose of the testbench checker is to verify the correctness of the BCD addition, ensure proper handling of carry correction scenarios, and confirm that the computed results match the expected outputs as per the design specification.

## Design Specification
The `bcd_adder` module performs Binary-Coded Decimal (BCD) addition on two 4-bit inputs (`a` and `b`) and generates a 4-bit sum along with a carry-out (`cout`). The module ensures proper BCD correction when the sum exceeds nine by adjusting the result and asserting the carry-out signal.

### Functionality
- Adds two BCD values and ensures that the sum remains within the valid BCD range.
- If the sum exceeds nine, the result is corrected by subtracting ten, and the carry-out signal is asserted.
- If the sum is nine or below, it remains unchanged, and the carry-out signal stays low.

### Inputs
- a [3:0] : 4-bit input representing a BCD value.
- b [3:0]: 4-bit input representing another BCD value.

### Outputs
-  sum[ 3:0]: 4-bit output representing the BCD-corrected sum of `a` and `b`.
- cout: Single-bit output indicating if a carry is generated during the BCD addition.

## Checker Requirements
- A task is implemented to compare the DUT output with the expected BCD sum and carry-out values.
- The task verifies whether the computed sum and carry-out match the expected results.
- If the values match, the test is marked as passed; otherwise, it is marked as failed.
- The log displays a pass/fail message for each test case, indicating the expected and actual results.

### Logging and Summary Reporting
- The total number of tests, passed cases, and failed cases are tracked throughout the simulation.
- A summary is displayed at the end, indicating whether all tests passed successfully or if any failures occurred.

## Deliverables
- Complete SystemVerilog Testbench Code.
- DUT instantiation as `uut`.
- Simulation stimulus generation for all valid input combinations.
- Checker to validate DUT outputs against expected values.
- Validation of BCD sum and carry-out behavior.
- Waveform file generation for analysis.
- Summary report of test results, including pass and fail counts.

## Example Outputs
For each test case, the testbench should:
- Verify the correctness of the BCD sum and carry-out signal.
- Display pass or fail messages based on expected versus actual values.
- Provide a final test summary with the number of successful and failed cases.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
