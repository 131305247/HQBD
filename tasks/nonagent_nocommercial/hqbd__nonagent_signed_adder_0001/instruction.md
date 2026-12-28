Complete the given sequential Verilog module named **`signedadder`** with the following interface. The module should add or subtract two signed 2's complement numbers, controlled by input signals and a state machine. A 2-bit status signal should be included to indicate the current state of the module.

---

## Interface

### Parameters
- `DATA_WIDTH` (integer): Defines the bit-width of the input and output operands.

### Inputs
- `i_clk`: Clock signal (1-bit).
- `i_rst_n`: Active-low synchronous reset (1-bit).
- `i_start`: Control signal to initiate the operation (1-bit).
- `i_operand_a` (`DATA_WIDTH` bits): First input operand, a signed 2's complement number.
- `i_operand_b` (`DATA_WIDTH` bits): Second input operand, a signed 2's complement number.
- `i_enable`: Enables the module operation; when deasserted, the module ignores `i_start` (1-bit) and disables all operations.
- `i_mode`: Determines the operation mode (1-bit):
  - `0`: Perform addition (`o_resultant_sum = i_operand_a + i_operand_b`).
  - `1`: Perform subtraction (`o_resultant_sum = i_operand_a - i_operand_b`).
- `i_clear`: Clears the result output to 0 and resets the state machine to **IDLE**.

### Outputs
- `o_resultant_sum` (`DATA_WIDTH` bits): Sum of the input operands (or difference if `i_mode = 1`), in signed 2's complement format.
- `o_overflow`: Indicates whether a signed overflow occurred (1-bit).
- `o_ready`: Indicates that the output values (`o_resultant_sum` and `o_overflow`) are valid after computation.
- `o_status` (2 bits): Represents the current state of the module:
  - `00`: IDLE state.
  - `01`: LOAD state.
  - `10`: COMPUTE state.
  - `11`: OUTPUT state.

---

## Behavior

### State Machine Flow
The module's behavior is controlled by a state machine with the following states:
- **IDLE (00)**: Default state where the module waits for `i_start` to be asserted while `i_enable` is high.
- **LOAD (01)**: Captures input operands `i_operand_a` and `i_operand_b` into internal registers.
- **COMPUTE (10)**: Performs the addition or subtraction operation based on `i_mode`.
- **OUTPUT (11)**: Updates the outputs `o_resultant_sum` and `o_overflow`, asserts `o_ready`, and transitions back to **IDLE**.


### Reset Behavior
- On `i_rst_n` assertion (`i_rst_n = 0`), the state machine resets to **IDLE**, and all internal registers and outputs return to their initial states.
- Reset is asynchronous with the clock signal.

### Overflow Detection
- A signed overflow occurs when:
  - Both operands are positive, and the result is negative.
  - Both operands are negative, and the result is positive.
- The `o_overflow` output reflects this condition.

### Assumptions
- Handle maximum and minimum 2's complement values (`+2^(DATA_WIDTH-1)-1` and `-2^(DATA_WIDTH-1)`).
- All the input signals are debounced and synced with i_clk.

---

## Example of Expected Verilog Code Structure
```verilog
module signedadder #(parameter DATA_WIDTH = 8)(
    input i_clk,
    input i_rst_n,
    input i_start,
    input i_enable,
    input i_mode,
    input i_clear,
    input [DATA_WIDTH-1:0] i_operand_a,
    input [DATA_WIDTH-1:0] i_operand_b,
    output reg [DATA_WIDTH-1:0] o_resultant_sum,
    output reg o_overflow,
    output reg o_ready,
    output reg [1:0] o_status
);
    //Add your code here

endmodule

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
