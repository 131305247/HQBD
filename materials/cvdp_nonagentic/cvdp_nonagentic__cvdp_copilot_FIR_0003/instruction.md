Please complete the given `fir_filter` Verilog module by adding the specific code sections: Set up the reset logic to zero `data_out` and the shift registers when reset is active. Cascade `data_in` through the shift registers on each clock edge. Dynamically select filter coefficients with a case statement depending on `window_type`. Calculate the output by summing the product of each shift register with its coefficient, then normalize this sum with a right shift.

---
### Module Interface
- **Inputs:**
  - `clk`: Clock input to synchronize filter operations.
  - `reset`: Asynchronous signal to reset the module.
  - `data_in [15:0]`: 16-bit sample input.
  - `window_type [1:0]`: Selector for the type of windowing applied to the filter coefficients.
- **Output:**
  - `data_out [15:0]`: 16-bit processed output.
---
### Module Functionality
- **Coefficient Management:**

1. **Rectangular Window (`2'b00`):**
   - Set coefficients to sequential values from 10 to 17, ensuring uniform weighting across all inputs.

2. **Hanning Window (`2'b01`):**
   - Use tapered coefficients that peak in the middle: `[2, 4, 8, 12, 12, 8, 4, 2]`, suitable for reducing spectral leakage.

3. **Hamming Window (`2'b10`):**
   - Assign coefficients `[3, 6, 9, 11, 11, 9, 6, 3]` to improve side-lobe roll-off compared to the Hanning window.

4. **Blackman Window (`2'b11`):**
   - Input coefficients `[1, 2, 5, 9, 9, 5, 2, 1]` to achieve maximum attenuation of side lobes.

- **Data Processing:**
  - Utilizes eight serially connected shift registers to delay input data sequentially for one clock cycle each.
  - Performs real-time FIR filtering by updating data within these registers every clock cycle.
- **Output Calculation:**
  - Computes output by summing the products of coefficients and data values from shift registers.
  - Applies a bit-shift operation (`>>> 4`) for normalization to adjust the range of the filter output.
---
### Reset Behavior
- **Immediate and Comprehensive:**
  - Resets all internal states and output to zero when reset is high, ensuring no carry-over effects.
---
### Latency
- **Fixed at Eight Clock Cycles:**
  - Corresponds to the number of shift registers, indicating the delay from input to output influence.
---
### Coefficient Details
- **Dynamic Adjustment:**
  - Coefficients are tailored to minimize specific unwanted frequency components depending on the chosen window type.
- **Scaling Effects:**
  - The chosen coefficients influence the overall gain of the filter, requiring potential adjustment in the scaling factor to maintain uniform output levels across different window types.

```
module fir_filter (
    input wire clk,                  // Clock signal
    input wire reset,                // Asynchronous reset
    input wire [15:0] data_in,       // Input data
    output reg [15:0] data_out,      // Filtered output data
    input wire [1:0] window_type     // Window type selector: 0-Rectangular, 1-Hanning, 2-Hamming, 3-Blackman
);

    reg [15:0] coeff0, coeff1, coeff2, coeff3, coeff4, coeff5, coeff6, coeff7;
    reg [15:0] shift_reg0, shift_reg1, shift_reg2, shift_reg3, shift_reg4, shift_reg5, shift_reg6, shift_reg7;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset logic here
        end else begin
            // Shift register updates
            // Coefficient selection based on window type
            // Output calculation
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
