Complete the given System Verilog code of **Set-Reset (SR) flip-flop**. 

The circuit responds to a **clock signal**, changing its state on the rising edge of the clock, and includes an asynchronous system reset input. When the reset is active, it overrides the current state and forces the output to a low state. This design will follow these core principles and provide a synchronous operation for the **Set** and **Reset** inputs while maintaining asynchronous reset behavior.

## SR Flip-Flop Design Specification

### Input/Output Configuration

#### Inputs (1-bit width each):
- **i_S**: Set signal
- **i_R**: Reset signal
- **i_clk**: Clock signal
- **i_rst_b**: Asynchronous active-low reset signal

#### Outputs (1-bit width each):
- **o_Q**: Output signal representing the stored state
- **o_Q_b**: Complement of the output signal (`o_Q`)

### Behavior and Data Flow

The SR flip-flop responds to changes in the **Set** and **Reset** inputs on the **rising edge of the clock signal** (`i_clk`). If **i_S** is high and **i_R** is low, the output (`o_Q`) is set to high. If **i_R** is high and **i_S** is low, the output is reset to low. If both inputs are low, the flip-flop holds its previous state. If both inputs are high, the state is considered **invalid**, and undefined behavior occurs.

In addition, the **system reset** (`i_rst_b`) operates asynchronously. When it is asserted (low), it overrides the clocked operations and forces the output (`o_Q`) to low, and `o_Q_b` to high, irrespective of `i_S` and `i_R`.

### Edge Cases

- **Asynchronous Reset**: When `i_rst_b` is low, it overrides any clocked operations and forces `o_Q` to low and `o_Q_b` to high, regardless of the clock signal or the values of **i_S** and **i_R**.
- **Invalid State**: If both **i_S** and **i_R** are high, the state is invalid, and the output will be undefined. Here, the output (`o_Q`) and `o_Q_b` are low.
- **Hold State**: When both **i_S** and **i_R** are low, the output holds its previous value.

### Truth Table
| i_S | i_R | o_Q (t+1) |
|---|---|---------|
| 0 | 0 |   o_Q(t)  |
| 0 | 1 |    0    |
| 1 | 0 |    1    |
| 1 | 1 | Invalid |



### Design Considerations
- Assume that i_S and i_R are not high simultaneously, as this leads to an indeterminate state.
- Assume that all i_S and i_R are properly debounced and synced with i_clk.

```verilog
module SR_flipflop(
    input i_S,        // Set input
    input i_R,        // Reset input
    input i_clk,      // Clock input
    input i_rst_b,    // Asynchronous active-low reset input
    output reg o_Q,   // Output Q
    output reg o_Q_b  // Inverted output Q
);

    // Always block triggered on the positive edge of the clock
    always @(posedge i_clk or negedge i_rst_b)
    begin
        if (!i_rst_b) // Asynchronous reset active-low
        begin
            o_Q <= 1'b0;  // Set output Q to 0
            o_Q_b <= 1'b1; // Set inverted output Q to 1
        end
        else
        begin
           // Insert the code here.
            end
        end
    end

endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
