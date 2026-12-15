Complete the given **sequential Arithmetic Logic Unit (ALU)** module in Verilog that performs various arithmetic and logical operations based on an input opcode. The ALU should operate synchronously with a clock signal and include an **active-low asynchronous reset** to initialize the output. Additionally, the ALU must incorporate a security feature that only allows operations if a provided input key matches an internal configurable 8-bit key.

## Design Requirements

1. **Inputs**:
   - `i_clk` (Clock signal)
   - `i_rst_b` (Active-low asynchronous reset)
   - `i_operand_a` (4-bit input operand)
   - `i_operand_b` (4-bit input operand)
   - `i_opcode` (3-bit input signal to specify the operation)
   - `i_key_in` (8-bit input security key)

2. **Outputs**:
   - `o_result` (8-bit result of the operation)

3. **Internal Configuration**:
   - A configurable 8-bit internal security key, `p_key`, with default to 0xAA.

4. **Functional Behavior**:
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

5. **Reset Behavior**:
   - If `i_rst_b` is deasserted (logic 0), `o_result` should be initialized to `8'b0`.


```verilog

module alu_seq (
    input i_clk,          // Clock signal
    input i_rst_b,        // Active-low asynchronous reset
    input [3:0] i_operand_a, // 4-bit input operand A
    input [3:0] i_operand_b, // 4-bit input operand B
    input [2:0] i_opcode,    // 3-bit operation code
    input [7:0] i_key_in,    // 8-bit security key input
    output reg [7:0] o_result // 8-bit operation result
);

// Write your code here.

endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
