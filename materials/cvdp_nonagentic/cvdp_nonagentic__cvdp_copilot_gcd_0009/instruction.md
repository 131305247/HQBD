The given design calculates the Greatest Common Divisor (GCD) of 2 inputs. Modify the existing RTL, to generate a design that is capable of calculating the GCD for three WIDTH-bit inputs using the existing `gcd_top` module instantiations. This file should be in SystemVerilog. The following changes need to be made to achieve this:
1) Add a top module `gcd_3_ip` with the same port list as `gcd_top` and a new WIDTH-bit input `C[WIDTH-1:0]` which will be the third input in the 3 input gcd calculation.
2) The module should instantiate two instances of `gcd_top` to simultaneously calculate the GCD of two pairs of input values: (`A`,`B`) and (`B`, `C`). A third instance of `gcd_top` should then be instantiated to compute the final GCD using the results from the first two calculations.
3) Latching of control signals of `gcd_top` needs to be done in order to make sure final gcd calculation happens only when intermediate 2 input gcd calculations are ready.

Latency and Timing:
- The design can have different latencies for different inputs.
- However, Latency is defined for the following scenarios:
  1) The best case occurs when A==B==C from the start: Latency = 5 cycles.
  2) The worst case occurs when `B`  and one more input take the maximum value  2<sup>WIDTH</sup>-1, and the remaining input takes the minimum value `1` : Latency = 2*(2<sup>WIDTH</sup> + 1) + 1 cycles.
  3) If `B` takes the minimum value `1` and at least one of the remaining inputs takes the maximum value  2<sup>WIDTH</sup>-1, and the third input is either maximum ( 2<sup>WIDTH</sup>-1) or minimum value (`1`) : Latency =  2<sup>WIDTH</sup> + 4

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
