The `gcd_top` module computes the GCD of two inputs `A` and `B` using the Euclidean algorithm.
 
The **Greatest Common Divisor (GCD)**, also known as the Greatest Common Factor (GCF) or Highest Common Factor (HCF), is the largest positive integer that divides two or more integers without leaving a remainder.

The Euclidean algorithm calculates the GCD by iteratively replacing the larger of two numbers with the difference between the two numbers. This process is repeated, reducing the larger number each time, until the two numbers become equal. At this point, the value of either number is the GCD of the original inputs.

Perform an **area optimization** by focusing on modifying the sequential logic and combinational logic. Ensure that:

- The optimized design retains **functional equivalence** and **latency** as the original module.
  - The control and datapath logic should be combined into a single FSM by removing the submodules, and their functionality should be implemented in `gcd_top` module.
- The interface of the `gcd_top` module should remain the same.
- The modifications lead to a measurable **reduction in area**, specifically in **wires** and **cells**.
- The minimum reduction threshold must be **12%** to be considered an improvement for wires or **8%** for cells.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
