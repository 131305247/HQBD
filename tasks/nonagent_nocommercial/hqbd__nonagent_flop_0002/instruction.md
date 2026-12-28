Complete the given SystemVerilog code of **JK flip-flop**. 

The circuit responds to a **clock signal**, changing its state on the rising edge of the clock, and includes an asynchronous system reset input. When the reset is active, it overrides the current state and forces the output to a low state. This design will follow these principles and provide synchronous operation for the **i_J** and **i_K** inputs while maintaining asynchronous reset behavior. 

## JK Flip-Flop Design Specification

### Input/Output Configuration

#### Inputs (1-bit width each):
- **i_J**: Set signal
- **i_K**: Reset signal
- **i_clk**: Clock signal
- **i_rst_b**: Asynchronous active-low reset signal

#### Outputs (1-bit width each):
- **o_Q**: Output signal representing the stored state
- **o_Q_b**: Complement of the output signal (`o_Q`)

### Behavior and Data Flow

The JK flip-flop responds to changes in the **J** and **K** inputs on the **rising edge of the clock signal** (`i_clk`). If **i_J** is high and **i_K** is low, the output `o_Q` is set to high and `o_Q_b` is set to low. If **i_K** is high and **i_J** is low, the output  `o_Q` is set to low and `o_Q_b` is set to high. If both inputs are low, the flip-flop holds its previous state. If both inputs are high, the flip-flop toggles, meaning the output will invert its previous state.

In addition, the **system reset** (`i_rst_b`) operates asynchronously. When it is asserted (low), it overrides the clocked operations and forces the output (`o_Q`) to low, and `o_Q_b` to high.

### Edge Cases

- **Asynchronous Reset**: When `i_rst_b` is low, it overrides any clocked operations and forces `o_Q` to low, regardless of the clock signal or the values of **i_J** and **i_K**.
- **Toggle State**: If both **i_J** and **i_K** are high, the flip-flop toggles its output, inverting the previous state of `o_Q`.
- **Hold State**: When both **i_J** and **i_K** are low, the output holds its previous value.

### Truth Table
| i_J | i_K | o_Q (t+1) |
|---|---|---------|
| 0 | 0 |   o_Q(t)  |
| 0 | 1 |    0    |
| 1 | 0 |    1    |
| 1 | 1 |  o_Q_b(t)  |

### Design Considerations
- Consider using edge-triggered design to mitigate glitches.
- Assume that all i_J and i_K are properly debounced and synced with i_clk.

```verilog
module JK_flipflop(
    input i_J,       // J input of the JK flip-flop
    input i_K,       // K input of the JK flip-flop
    input i_clk,     // Clock input
    input i_rst_b,   // Asynchronous reset, active low
    output reg o_Q,  // Q output
    output reg o_Q_b // Inverted Q output
);

    // Always block triggered on the rising edge of the clock or the falling edge of the reset
    always @(posedge i_clk or negedge i_rst_b)  //Edge triggering will allow to stop race condition and toggle Q when J,K =1,1.
    begin
        if (!i_rst_b) // If reset is active (low)
        begin
            o_Q <= 1'b0;   // Set Q to 0
            o_Q_b <= 1'b1; // Set Q_b to 1 (inverted Q)
        end
        else
        begin
           // Insert code here.
    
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
