Complete the given parameterized **`adc_data_rotate`** module in System Verilog. The module will perform bitwise rotation of ADC data based on specified control inputs. It should operate synchronously with a clock signal and provide a status signal to indicate the rotation operation.


### Parameterization
- The module supports parameterized data width, `DATA_WIDTH`, with a default value of 8 bits. This allows the module to handle various input data sizes.

### Inputs
- **`i_clk`** (logic): Clock signal to synchronize the module’s operation.
- **`i_rst_n`** (logic): Active-low reset signal. When asserted (`i_rst_n = 0`), all outputs reset to their idle state.
- **`i_adc_data_in`** (logic [`DATA_WIDTH`-1:0]): Input data to be rotated.
- **`i_shift_count`** (logic [3:0]): Specifies the number of bits to rotate. Supports up to 15-bit rotation.
- **`i_shift_direction`** (logic): Controls the rotation direction:
  - `0`: Left Rotate
  - `1`: Right Rotate

### Outputs
- **`o_processed_data`** (logic [`DATA_WIDTH`-1:0]): The rotated result of the input `i_adc_data_in`.
- **`o_operation_status`** (logic): Indicates the operation state:
  - `0`: Reset state
  - `1`: Active rotation

### Reset Behavior
- When `i_rst_n` is asserted (`i_rst_n = 0`):
  - `o_processed_data` resets to `0`.
  - `o_operation_status` resets to `0`.

### Rotation Behavior
- On the rising edge of `i_clk` and when `i_rst_n = 1`, the module performs:
  - **Left Rotate** (`i_shift_direction = 0`): Bits shifted out from the left re-enter on the right.
  - **Right Rotate** (`i_shift_direction = 1`): Bits shifted out from the right re-enter on the left.

### Operation Status
- During rotation, `o_operation_status` is set to `1` to indicate an active state.

---

## Constraints and Edge Cases

- **Edge Cases**:
  - Handle rotation amounts of 0 and `DATA_WIDTH` effectively (e.g., rotation by `0` bits should result in no change).
  - Ensure correct behavior when `i_shift_count` exceeds `DATA_WIDTH`.

- **Clock Polarity**:
  - Rotation operations occur at the rising edge of the clock (`i_clk`).

```systemverilog

module adc_data_rotate #(
    parameter DATA_WIDTH = 8 // Parameterized data width
)(
    // Inputs
    input logic                     i_clk,             // Clock signal
    input logic                     i_rst_n,           // Active-low reset
    input logic [DATA_WIDTH-1:0]    i_adc_data_in,     // Input ADC data
    input logic [3:0]               i_shift_count,     // Number of bits to shift
    input logic                     i_shift_direction, // Shift direction (0: Left, 1: Right)

    // Outputs
    output logic [DATA_WIDTH-1:0]   o_processed_data,  // Rotated output data
    output logic                    o_operation_status // Operation status
);

    // Module implementation here

endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
