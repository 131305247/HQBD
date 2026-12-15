The provided `divider` module performs unsigned division of an 18-bit fixed-point `dividend` by a given `divisor`, producing the corresponding quotient (`dv_out`). The design implements an iterative Gold-Schmidt division algorithm, managed by a finite-state machine (FSM).
The Gold-Schmidt division is one of the popular fast division methods. It uses an iterative process of repeatedly multiplying both the dividend (N<sub>i-1</sub>) and divisor (D<sub>i-1</sub>) by a common factor (F<sub>i</sub>), chosen such that the divisor (D<sub>i</sub>) converges to 1. This causes the dividend (N<sub>i</sub>) to converge to the sought quotient after a sufficient number of iterations.

The steps for Goldschmidt division are:
- Step 1 : Generate an estimate for the multiplication factor F<sub> i </sub> .
    - F<sub>i</sub> = 2 - D<sub>{i-1}</sub>

- Step 2 : Multiply the dividend and divisor by F<sub> i </sub> .
    - D<sub>i</sub> = F<sub>i</sub> * D<sub>{i-1}</sub>
    - N<sub>i</sub> = F<sub>i</sub> * N<sub>{i-1}</sub>
    
- Step 3 : If the set number of iterations is complete, return the dividend as the result of division, otherwise, loop to step 1.

Dividend has to be prescaled so that 0 < D < 1. This means that before starting the computation for the result we right shift the dividend and divisor till the time the dividend has only 0s in the integer bits.

Implementation parameters:
- Iterations: 10
- Signal Widths: 18-bit total data width with 9-bit fraction. This will be the bit width for `dividend`, `divisor`, and `dv_out`.
- In step 2 of Gold-Schmidt algorithm the multiplication output can be up to 48 bits long. However we select only the middle 18 bits for the next stage of computation which is bits [26:9].

Perform a **latency optimization** by focusing on modifying both combinational logic and sequential logic. Ensure that:

- The optimized design retains **functional equivalence**.
- The interface module should remain the same.
- The latency should be reduced by exactly **12** clock cycles by using only 2 instances of module `reg18`.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
