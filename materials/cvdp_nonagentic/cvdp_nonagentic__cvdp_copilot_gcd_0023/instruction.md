The given RTL module currently computes the Greatest Common Divisor (GCD) of two integers using a subtraction-based algorithm (Euclid’s algorithm) where, in each step, it subtracts the smaller number from the larger number until both numbers become equal. When they are equal, that value is the GCD. Modify the existing code to calculate the GCD using Stein's algorithm. Implement the changes in SystemVerilog. 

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
    - In either case, the GCD is  2<sup>k</sup> *b, where k is the number of factors of 2 removed in Step 1.

---

### Modification required

1. **Remove Unnecessary Signals**
- Remove the port `greater_than` from `gcd_datapath` and `gcd_controlpath` module port list.

2. **Modify the Control FSM and Datapath module:**
- Modify the FSM to execute each step of the Steins Algorithm explained above with one clock cycle per step and exit computation only if both updated A and B become equal. If only one of A or B is 0, modify it the be equal to the other variable.
- Modify the datapath module to perform division and multiplication by 2 as required by Stein's algorithm instead of the subtraction implemented currently.
3. **Introduce a Register to Track Factored-Out Twos:**
- In Stein’s algorithm, you must keep track of how many times you remove a factor of two from both operands. Add a register to the datapath to store this count. Each time you find both numbers even, right-shift both by 1 and increment the register.

---

### Assumptions and constraint
- The inputs `A` and `B` will always be non-negative integers.
- The reset behavior and constraints of the existing `gcd_top` module should still be valid. Retain the original top module (`gcd_top`) interface.
- If both inputs are zero the output should be 0, if only one input is zero the output should be the other input.

---
### Latency
- When both inputs are equal Latency=3 (1 clock cycle each for: Latching inputs, identifying inputs are equal and moving to final stage, and finalizing and assigning output)
- When only one of the inputs is 0, Latency=4 (1 clock cycle each for: Latching inputs, equalizing registers by copying the non-zero value into both, detecting equality and transitioning to the final stage, and finalizing and assigning output)
- For other cases, the latency will depend upon the number of steps of Stein's algorithm executed to compute the GCD for the input pair as described below:
   - 1 clock cycle for latching the inputs
   - 1 clock cycle for identifying equality and moving to final stage of FSM
   - 1 clock cycle per step executed of Stein's algorithm. This includes checking the equality of modified `A` and `B` with each other or with zero, and performing the modification based on the criteria met. 
   - 1 clock cycle for finalizing and assigning output 

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
