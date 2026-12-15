The provided `divider` module performs **unsigned integer division** of a given `dividend` by a given `divisor` and provides the resulting `quotient` and `remainder`. The design uses an iterative **non-restoring** division algorithm, controlled by a finite-state machine (FSM). 

The non-restoring division is a division technique for unsigned binary values that simplifies the procedure by eliminating the restoring phase.

### Non-Restoring Division Algorithm Steps

- Step-1: First the registers are initialized with corresponding values (Q = Dividend, M = Divisor, A = 0, N = number of bits in dividend)
- Step-2: Check the sign bit of register A (MSB of the register A which is treated as the signed bit).
- Step-3: If it is 1, shift left content of AQ (concatenation of A and Q) by 1 bit and perform A = A+M, otherwise shift left AQ by 1 bit and perform A = A-M (means add 2’s complement of M to A and store it to A)
- Step-4: Again check the sign bit of register A
- Step-5: If sign bit is 1, Q[0] become 0 otherwise Q[0] become 1 (Q[0] means least significant bit of register Q)
- Step-6: Decrements value of N by 1
- Step-7: If N is not equal to zero go to Step 2 otherwise go to next step
- Step-8: If sign bit of A is 1, then perform A = A+M
- Step-9: Register Q contains quotient and A contains remainder.


Perform an **area optimization** by focusing on modifying the sequential logic and combinational logic. Ensure that:

- The optimized design retains **functional equivalence** and **latency** as the original module.
- The interface of the `divider` module should remain the same.
- The modifications lead to a measurable **reduction in area**, specifically in **wires** and **cells**.
- The minimum reduction threshold must be **4%** to be considered an improvement for wires and **11%** for cells.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
