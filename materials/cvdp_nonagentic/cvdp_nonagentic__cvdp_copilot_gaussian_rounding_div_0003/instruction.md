Complete the `divider` RTL module given below to implement a non-restoring division for division. The `divider` module performs **unsigned integer division** of a given `dividend` by a given `divisor` and provides the resulting `quotient` and `remainder`. The design uses an iterative **non-restoring** division algorithm, controlled by a finite-state machine (FSM). 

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

---

## Non-Restoring Division Algorithm Example: 11 ÷ 3 (4-bit Example)

Suppose we have:
- Dividend (Q) = 1011
- Divisor (M) = 0011
- Accumulator (A) = 0000
- Number of bits (n) = 4

**Step-by-Step Algorithm** 

1. Initial Setup:
- Q = 1011
- M = 0011
- A = 0000
- N = 4

2. First Iteration:
- Shift Left AQ: A = 0000, Q = 1011 becomes A = 0001, Q = 0110
- Perform Operation: A = A – M = 0001 – 0011 = 1110
- Sign Bit of A: 1
- Update Q[0]: 0
- Decrement N: N = 3

3. Second Iteration:
- Shift Left AQ: A = 1110, Q = 0110 becomes A = 1100, Q = 1100
- Perform Operation: A = A + M = 1100 + 0011 = 1111
- Sign Bit of A: 1
- Update Q[0]: 0
- Decrement N: N = 2

4. Third Iteration:
- Shift Left AQ: A = 1111, Q = 1100 becomes A = 1111, Q = 1000
- Perform Operation: A = A + M = 1111 + 0011 = 0010 
- Sign Bit of A: 0
- Update Q[0]: 1
- Decrement N: N = 1

5. Fourth Iteration:
- Shift Left AQ: A = 0010, Q = 1001 becomes A = 0101, Q = 0010
- Perform Operation: A = A - M = 0101 - 0011 = 0010
- Sign Bit of A: 0
- Update Q[0]: 1
- Decrement N: N = 0

6. Final Adjustment:
- Sign Bit of A: 0 (no additional adjustment needed)
- Final Result: Quotient (Q) = 0011 (3 in decimal)
- Remainder (A) = 0010 (2 in decimal)

---

## Parameters

- **`WIDTH`**  
  - *Default*: 8
  - *Constraint*: Must be greater than 1  
  - *Description*: Bit-width of the `dividend` and `divisor`, and thus of the `quotient` and `remainder`.

---

## Port List

| **Port Name**  | **Direction** | **Width**       | **Description and Constraints**                                                                                                                                                             |
|----------------|---------------|-----------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **`clk`**      | input         | 1 bit           | Main clock input. All operations occur on the rising edge of this signal.                                                                                                                   |
| **`rst_n`**    | input         | 1 bit           | Active-low asynchronous reset. When asserted (0), resets the internal state machine, outputs and registers to their initial states.                                                         |
| **`start`**    | input         | 1 bit           | When pulsed high, it indicates that valid inputs (`dividend` and `divisor`) are available and a new division operation should begin on the next rising clock edge.                          |
| **`dividend`** | input         | `WIDTH` bits    | Dividend (the numerator) for the division operation. Must be greater than or equal to 0 and Less than 2<sup>(WIDTH)</sup>-1                                                                 |
| **`divisor`**  | input         | `WIDTH` bits    | Divisor (the denominator) for the division operation. Must be greater than 0 and Less than 2<sup>(WIDTH-1)</sup>-1.                                                                         |
| **`quotient`** | output        | `WIDTH` bits    | The integer division result, valid once the module completes the division and `valid` is asserted. The output value is held till the computation of the next set of inputs is completed.    |
| **`remainder`**| output        | `WIDTH` bits    | The remainder from the division, valid once the module completes the division and `valid` is asserted. The output value is held till the computation of the next set of inputs is completed.|
| **`valid`**    | output        | 1 bit           | Asserted high when the output (`quotient` and `remainder`) is valid.Remains asserted after the calculation is completed till the `start` input is driven low.                               |

---

## Finite-State Machine (FSM)

1. **IDLE**  
   - **Default/Reset state**.  
   - Waits for `start` to be asserted.  
   - On `start`, loads the `dividend` and `divisor` into internal registers, resets the `quotient` and `remainder` registers, and transitions to **BUSY**.

2. **BUSY**  
   - Performs the **non-restoring** algorithm for `WIDTH` iterations.  

3. **DONE**  
   - Asserts `valid` to indicate outputs are ready.  
   - Stays in **DONE** until `start` is de-asserted, then returns to **IDLE**.

---

## Latency Considerations
Total Latency = WIDTH + 2 cycles
- **1 cycle** overhead when transitioning from **IDLE** to **BUSY** (registering inputs).  
- **`WIDTH` cycles** in the **BUSY** state (one bit processed each cycle).  
- **1 cycle** in the **DONE** state, where `valid` is asserted.

---

```verilog
module divider #
(
    parameter WIDTH = 32
)
(
    input  wire                  clk,
    input  wire                  rst_n,      // Active-low asynchronous reset
    input  wire                  start,      // Start signal for new operation
    input  wire [WIDTH-1 : 0]    dividend,   // Dividend (numerator)
    input  wire [WIDTH-1 : 0]    divisor,    // Divisor (denominator)
    output wire [WIDTH-1 : 0]    quotient,   // Result of the division
    output wire [WIDTH-1 : 0]    remainder,  // Remainder after division
    output wire                  valid       // Indicates output is valid
);

    localparam AW = WIDTH + 1;
    // Simple 3-state FSM
    localparam IDLE = 2'b00;
    localparam BUSY = 2'b01;
    localparam DONE = 2'b10;

    reg [1:0] state_reg, state_next;

    // A+Q combined into one WIDTH + 1 + WIDTH register:
    reg [AW+WIDTH-1 : 0] aq_reg,   aq_next;

    // Divisor register
    reg [AW-1 : 0]       m_reg,    m_next;

    // Iterate exactly WIDTH times
    reg [$clog2(WIDTH)-1:0] n_reg, n_next;

    // Final outputs
    reg [WIDTH-1:0] quotient_reg, quotient_next;
    reg [WIDTH-1:0] remainder_reg, remainder_next;
    reg valid_reg, valid_next;

    // Assign the top-level outputs
    assign quotient  = quotient_reg;
    assign remainder = remainder_reg;
    assign valid     = valid_reg;

   //Insert code here for non-restoring division

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
