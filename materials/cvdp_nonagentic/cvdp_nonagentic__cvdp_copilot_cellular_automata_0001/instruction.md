Complete the partial RTL module `pseudoRandGenerator_ca` to implement a **pseudorandom number generator (PRNG)** based on **Cellular Automata (CA)**.  Cellular Automata is a discrete model consisting of grid cells where each cell has a state (0 or 1), and its state at the next time step depends on its current state and the states of its neighbors. **Rules 90** and **150** are well-known rules used in **CA** that can be utilized for the PRNGs because of their inherent randomness and ability to generate maximal length sequences.  The following describes the rules:

1. **Rule 90**: For each cell, the new state is the XOR of its left and right neighbors.
2. **Rule 150**: For each cell, the new state is the XOR of its current state and both its left and right neighbors.

Using the combination of these rules, generate a CA-based pseudorandom sequencer using **rules 90** and **150** to generate 16-bit maximal length sequences.

## Functional Description of design

- The sequential logic updates the 16-bit output (`CA_out`) on the rising edge of the clock.

- Initialization (`reset`): When the reset signal is high, the generator initializes its internal state (`CA_out`) with the value from the `CA_seed` input. This makes the generator deterministic for the same seed value.

- CA_seed(16-bit,[15:0]): 16-bit combination value used as the starting point from reset for generating pseudo-random numbers.

- Pseudo-Random Number Generation: After `reset` is de-asserted, the Cellular Automata evolves based on the combination of **Rule 90** and **Rule 150**. Each clock cycle produces a new state, which behaves pseudo-randomly based on the initial seed value. The sequence generated will always be the same for a given seed.

- `CA_out`: The 16-bit `CA_out` is updated on each clock cycle, producing a pseudo-random output. This output can be used in applications requiring pseudo-random numbers.

## Partial RTL code

```verilog
module pseudoRandGenerator_ca (
    input  logic       clock,    // Clock input
    input  logic       reset,    // Active-high synchronous Reset
    input  logic [15:0] CA_seed,  // 16-bit Cellular Automata seed
    output logic [15:0] CA_out    // 16-bit Cellular Automata output
);

    logic q1, q2, q3, q4, q5, q6, q7, q8;
    logic q9, q10, q11, q12, q13, q14, q15, q16;

    // Insert code here for the calculation of Rule 90 and Rule 150 to each bit of 
    // output and bit movement in the CA-based shift register with configuration 
    // R90-R90-R150-R90-R150-R90-R150-R90-R150-R90-R150-R90-R150-R90-R150-R90.

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
