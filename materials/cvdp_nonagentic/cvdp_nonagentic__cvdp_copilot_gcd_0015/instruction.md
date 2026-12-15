The given design calculates the Greatest Common Divisor (GCD) of 3 inputs. Modify the existing RTL to generate a design that is capable of calculating the Least Common Multiple (LCM) of three `WIDTH`-bit inputs using the existing `gcd_3_ip` module instantiations. This file should be in SystemVerilog.

The following formula shows how to calculate the LCM of 3 inputs using GCD:

```
LCM(A, B, C) = (A * B * C) / GCD(A * B, B * C, C * A)
```

Make the following changes:

- Add a top module `lcm_3_ip` that uses the following port list, and uses the existing `gcd_3_ip` module to calculate the LCM of 3 inputs.

  ```verilog
  module lcm_3_ip #(
     parameter WIDTH = 4                    // Input bit-width
     )(
     input                         clk,     // Clock signal. The design should be synchronized to the positive edge of this clock signal
     input                         rst,     // Active high Synchronous reset signal
     input  [WIDTH-1:0]            A,       // WIDTH bit input
     input  [WIDTH-1:0]            B,       // WIDTH bit input
     input  [WIDTH-1:0]            C,       // WIDTH bit input
     input                         go,      // Active high Start signal for LCM computation
     output logic  [3 * WIDTH-1:0] OUT,     // Computed LCM. 3*WIDTH bits wide
     output logic                  done     // Signal indicating that the computation is complete
  );
  ```

- Ensure that the signals use appropriate bit widths to accommodate the multiplication and division operations without resulting in overflows.
- Add logic to calculate the LCM using the GCD value calculated by the `gcd_3_ip` module. Ensure that this logic adds only 2 clock cycles of additional latency (Total latency=GCD computation latency+2 clock cycles).
- Assume all the inputs will be non-zero positive integers.
- The clock and reset behavior and GCD computation should be maintained the same as the `gcd_3_ip` module.
- The `OUT` signal is valid and updated only along with the assertion of `done` to high at the positive edge of the clock. Otherwise, it holds the previously computed LCM value. `done` will be high for 1 clock cycle for a valid computed output. The `OUT` and `done` signals are reset to 0 when rst is active high.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
