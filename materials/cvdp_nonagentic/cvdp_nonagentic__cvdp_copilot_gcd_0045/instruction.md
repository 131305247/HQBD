The `gcd_top` module computes the GCD of two inputs `A` and `B` using the Stein's algorithm.
 
The **Greatest Common Divisor (GCD)**, also known as the Greatest Common Factor (GCF) or Highest Common Factor (HCF), is the largest positive integer that divides two or more integers without leaving a remainder.

Stein’s algorithm or binary GCD algorithm is an algorithm that computes the greatest common divisor of two non-negative integers. Stein’s algorithm replaces division with arithmetic shifts, comparisons, and subtraction. Following is the algorithm to find GCD using Stein’s algorithm gcd(a, b):
- Base case:
    - If both a and b are 0, gcd is zero gcd(0, 0) = 0.
    - gcd(a, 0) = a and gcd(0, b) = b because everything divides 0.

- Step 1: Remove Common Factors of 2:
    - If a and b are both even, gcd(a, b) = 2*gcd(a/2, b/2) because 2 is a common divisor. Multiplication with 2 can be done with a bitwise shift operator.

- Step 2: Handling Even and Odd Cases:
    - If a is even and b is odd, gcd(a, b) = gcd(a/2, b). Similarly, if a is odd and b is even, then gcd(a, b) = gcd(a, b/2). It is because 2 is not a common divisor.

- Step 3: Handling Odd Numbers:
    - If both a and b are odd, then gcd(a, b) = gcd(|a-b|/2, b). Note that the difference between two odd numbers is even

- Step 4:Final GCD:
    - Repeat steps 1–3 until a = b, or until a = 0. 
    - In either case, the GCD is 2<sup>k</sup> *b, where k is the number of factors of 2 removed in Step 1.


Perform an **area optimization** by focusing on modifying the sequential logic and combinational logic. Ensure that:

- The optimized design retains **functional equivalence** and **latency** as the original module.
  - The control and datapath logic should be combined into a single FSM by removing the submodules, and their functionality should be implemented in `gcd_top` module.
- The interface of the `gcd_top` module should remain the same.
- The modifications lead to a measurable **reduction in area**, specifically in **wires** and **cells**.
- The minimum reduction threshold must be **8%** to be considered an improvement for wires and **2%** for cells.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
