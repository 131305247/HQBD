Modify the SystemVerilog testbench `tb_brent_kung_adder` to add the checker functionality to test the `brent_kung_adder` module. The testbench provided in the context already has a stimulus generator for many test cases. The purpose of the testbench checker is to verify the functionality of the Brent Kung Adder against the given design specification.

## **Design Specification**:
The `brent_kung_adder` module implements a 32-bit adder using the Brent-Kung parallel prefix adder architecture. It performs efficient addition of two 32-bit numbers along with a carry-in signal and produces the resulting 32-bit sum and carry-out by going through a series of hierarchical stages. This adder module optimizes the carry propagation and offers better performance for high-speed arithmetic operations.

The `brent_kung_adder` module has the following interface:

## Interface:
###  Inputs:
- `a (32-bit, [31:0])`: A 32-bit input representing the first operand in the addition operation.
- `b (32-bit, [31:0])`: A 32-bit input representing the second operand in the addition operation.
- `carry_in (1-bit)`: The input carry bit that is added to the sum. This can be used to perform multi-bit additions.

### Outputs:
- `sum (32-bit, [31:0])`: The 32-bit sum output after performing the addition of inputs `a`, `b`, and `carry_in`.
- `carry_out (1-bit)`: The output carry bit that indicates if a carry has been generated during the addition operation.

## Module Functionality: 
The brent_kung_adder implements the Brent-Kung parallel prefix structure to efficiently calculate carries and sums. It divides the addition into multiple stages where:
- The first stage generates the propagate and generate signals (P1 and G1).
- The subsequent stages compute the higher-level propagate and generate signals by recursively combining the results from the previous stage.
- The carry signals (C[1] to C[32]) are calculated based on the propagate and generate signals.
- The sum is then computed by XOR'ing the propagate signals with the carry signals.
- The carry-out is determined by the final carry signal (C[32]).

## Edge Cases and Stress Testing:
- The testbench includes edge cases such as adding large values, performing overflows, and handling carry-in and carry-out operations.
- Stress testing involves adding random values to test the correctness of the adder.

## **Checker Requirements**:
### **Validation Logic** :
- Implement task (`check_results`)  that compares the actual output against expected results.
   - Checking operation: (`sum == expected_sum` && `carry_out == expected_carry_out`).
- Display results (pass/fail) for each test case. 
- Provide and error messages when they actual outputs and expected outputs do not match.

## Deliverables:
Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `brent_kung_adder` module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
