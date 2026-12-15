Create a **SystemVerilog testbench checker** with detailed stimulus to test using checker and to validate the `alu_seq` module by applying exhaustive test scenarios and verifying the correctness of its **ALU** output. The testbench should ensure:

- Comprehensive **input stimulus** generation covering all possible cases.
- **Checker Generation** of the ALU output.
- **Coverage measurement** to confirm all relevant scenarios are tested.

---
## **Instantiation**
Name the instance of the RTL as `dut`.

## **RTL Parameter Inputs - Outputs and Functional behaviour**

### **Inputs**:
   - `i_clk` (Clock signal)
   - `i_rst_b` (Active-low asynchronous reset)
   - `i_operand_a` (4-bit input operand)
   - `i_operand_b` (4-bit input operand)
   - `i_opcode` (3-bit input signal to specify the operation)
   - `i_key_in` (8-bit input security key)

### **Outputs**:
   - `o_result` (8-bit result of the operation)

### **Parameter**:
   - A configurable 8-bit internal security key, `p_key`, with default to 0xAA.

### **Functional Behavior**:
   - If `i_key_in` matches the internal key, the ALU operations are active and follow the behavior described below:
     - **Addition** (`i_opcode = 000`): Perform `i_operand_a + i_operand_b`.
     - **Subtraction** (`i_opcode = 001`): Perform `i_operand_a - i_operand_b`.
     - **Multiplication** (`i_opcode = 010`): Perform `i_operand_a * i_operand_b`.
     - **Bitwise AND** (`i_opcode = 011`): Perform `i_operand_a & i_operand_b`.
     - **Bitwise OR** (`i_opcode = 100`): Perform `i_operand_a | i_operand_b`.
     - **Bitwise NOT** (`i_opcode = 101`): Negate `i_operand_a` (i.e., `~i_operand_a`).
     - **Bitwise XOR** (`i_opcode = 110`): Perform `i_operand_a ^ i_operand_b`.
     - **Bitwise XNOR** (`i_opcode = 111`): Perform `~(i_operand_a ^ i_operand_b)`.
   - If `i_key_in` does not match the internal key:
     - The output `o_result` should remain `8'b0`, and no operation is performed.

### **Reset Behavior**:
   - If `i_rst_b` is low (logic 0), `o_result` should be initialized to `8'b0`.
---
## Stimulus and checker generation

1. **Initial Reset**
   - Drive `i_rst_b = 0` at simulation start.
   - Randomize `i_operand_a`, `i_operand_b`, `i_opcode`, and `i_key_in`.
   - Verify `o_result` remains `8'b0`.
   - De-assert `i_rst_b` (to `1`); confirm output stays `8'b0` until the first valid operation.

2. **Reset During Operation**
   - With `i_key_in = 0xAA` and a valid opcode (e.g., `000` for addition), assert `i_rst_b = 0`.
   - Confirm `o_result` goes to `8'b0`.
   - De-assert `i_rst_b` back to `1`; validate normal ALU operation continues.

3. **Key Mismatch**
   - Use `i_key_in` values not equal to `0xAA` (e.g., `0x55`, `0xBB`) while cycling through multiple opcodes.
   - Confirm that `o_result` remains `8'b0` regardless of opcode or operands.

4. **Key Match**
   - Drive `i_key_in = 0xAA` (matching `p_key`).
   - Verify each opcode (`000` to `111`) works correctly, using a range of `i_operand_a` and `i_operand_b`:
     - **Add (000)**: Test operands `0+0`, `15+15`, random pairs.
     - **Sub (001)**: Test operands `15-0`, `0-15`, `15-15`, random.
     - **Mul (010)**: Test `0×anything`, `15×15`, random pairs.
     - **AND (011)**: Check `0xF & 0xF`, `0x0 & 0x0`, random.
     - **OR (100)**: Check `0xF | 0xF`, `0x0 | 0x0`, random.
     - **NOT (101)**: Only `i_operand_a` matters; iterate from `0x0` to `0xF`.
     - **XOR (110)**: Check `0xF ^ 0xF`, `0x0 ^ 0x0`, random.
     - **XNOR (111)**: Check complements (`0xF`, `0x0`) and random pairs.

5. **Rapid Opcode Switching**
   - Change `i_opcode` each clock cycle (with `i_key_in = 0xAA`), and update `i_operand_a`/`i_operand_b` randomly.
   - Ensure outputs match expected ALU results on each rising clock edge.

6. **Key Toggling**
   - Alternate `i_key_in` between valid (`0xAA`) and invalid values across different clock cycles.
   - Confirm output transitions between correct ALU results (when key matches) and `8'b0` (when key mismatches).

## Simulation
- Reset the dut and initialize inputs.
- Apply the test cases sequentially.
- Log errors if any discrepancies are found between dut outputs and the model using `$error`.

## Deliverables
Provide the complete SystemVerilog testbench code with:
1. dut instantiation.
2. Implement a behavioral model to replicate the expected functionality.
3. Test scenarios validating the dut against the expected behavior.
4. Compare the outputs from the DUT with the model using checkers
5. Log messages indicating pass/fail status for each test case.
---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
