Complete the existing `divider` module given below to implement **Gold-Schmidt Division** algorithm for the division of unsigned 18-bit fixed-point numbers. (Division by 0 not handled)

The Gold-Schmidt division is one of the popular fast division methods. It uses an iterative process of repeatedly multiplying both the dividend (N<sub>i-1</sub>) and divisor (D<sub>i-1</sub>) by a common factor (F<sub>i</sub>), chosen such that the divisor (D<sub>i</sub>) converges to 1. This causes the dividend (N<sub>i</sub>) to converge to the sought quotient after sufficient number of iterations.

The steps for Goldschmidt division are:
- Step 1 : Generate an estimate for the multiplication factor F<sub> i </sub> .
    - F<sub>i</sub> = 2 - D<sub>{i-1}</sub>

- Step 2 : Multiply the dividend and divisor by F<sub> i </sub> .
    - D<sub>i</sub> = F<sub>i</sub> * D<sub>{i-1}</sub>
    - N<sub>i</sub> = F<sub>i</sub>*N<sub>{i-1}</sub>
- Step 3 : If the set number of iterations is complete, return the dividend as the result of division, otherwise, loop to step 1.

Dividend has to be prescaled so that 0 < D < 1. This means that before starting the computation for the result we right shift the dividend and divisor till the time the dividend has only 0s in the integer bits.

Implementation parameters:
- Iterations: 10
- Signal Widths: 18-bit total data width with 9-bit fraction. This will be the bit width for `dividend`, `divisor`, and `dv_out`.
- In step 2 of Gold-Schmidt algorithm the multiplication output can be up to 48 bits long. However we select only the middle 18 bits for the next stage of computation which is bits [26:9].

Pipeline the iterations of calculation.

---

## Latency considerations

Total Latency = 3 + (Number of iterations) = 13
- 1 clock cycle to register the input dividend and divisor.
- 1 clock cycle to register the prescaled values.
- 1 clock cycle per stage of computation.
- 1 clock cycle to register the output.

---

## Port List

| **Port Name**  | **Direction** | **Width**       | **Description and Constraints**                                                                                                                                                             |
|----------------|---------------|-----------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **`clk`**      | input         | 1 bit           | Main clock input. All operations occur on the rising edge of this signal.                                                                                                                   |
| **`rst_n`**    | input         | 1 bit           | Active-low synchronous reset. When asserted (0), resets the internal state machine, outputs and registers to their initial states.                                                         |
| **`start`**    | input         | 1 bit           | When pulsed high, it indicates that valid inputs (`dividend` and `divisor`) are available and a new division operation should begin on the next rising clock edge.                          |
| **`dividend`** | input         | 18 bits    | Dividend (the numerator) for the division operation. Must be greater than or equal to 0 and Less than 2<sup>(9)</sup>-1                                                                 |
| **`divisor`**  | input         | 18 bits    | Divisor (the denominator) for the division operation. Must be greater than 0 and Less than 2<sup>(9)</sup>-1.                                                                         |
| **`dv_out`** | output        | 18 bits    | The division result, valid once the module completes the division and `valid` is asserted. The output value is held till the computation of the next set of inputs is completed.    |
| **`valid`**    | output        | 1 bit           | Asserted high when the output (`dv_out`) is valid. Remains asserted for 1 clock cycle after the calculation is complete.                                                  |

---

```verilog
//////////////////////////////////////////////
// Top-Level Gold-Schmidt Division Module
//////////////////////////////////////////////
module divider (
    input  logic         clk,
    input  logic         rst_n,
    input  logic         start,
    input  logic [17:0]  dividend,
    input  logic [17:0]  divisor,
    output logic [17:0]  dv_out,
    output logic         valid
);

    //////////////////////////////////////////////
    // Local parameters
    //////////////////////////////////////////////
    localparam logic [17:0] TWO  = 18'b000000010_000000000;
    localparam logic [17:0] ZERO = 18'b000000000_000000000;

    //////////////////////////////////////////////
    // Internal signals
    //////////////////////////////////////////////
    logic [17:0] D_0, N_0;
    logic [17:0] D, D2, D4, D6, D8, D10, D12, D14, D16, D18, D20;
    logic [17:0] N, N2, N4, N6, N8, N10, N12, N14, N16, N18, N20, N21;
    logic [17:0] F, F1, F2, F3, F4, F5, F6, F7, F8, F9;
    logic [47:0] D1, N1, D3, N3, D5, N5, D7, N7, D9, N9, D11, N11, D13, N13, D15, N15, D17, N17, D19, N19;

    // Pipeline stage flags
    logic st1, st2, st3, st4, st5, st6, st7, st8, st9, st10, st11, st12;

    //Insert code here for 10 stage Gold-Schmidt division algorithm

endmodule

////////////////////////////////////////////////
// Pre-scaling (Prescaling) Module
////////////////////////////////////////////////
module pre_scaler (
    input  logic [17:0] a,  // unsigned divisor
    input  logic [17:0] c,  // unsigned dividend
    output logic [17:0] b,  // prescaled divisor
    output logic [17:0] d   // prescaled dividend
);

    always_comb begin : SHIFT_LOGIC
    // Insert Code here for scaling the inputs such that input a is <1.
    end

endmodule


////////////////////////////////////////////////
// Single-bit DFF
////////////////////////////////////////////////
module dff1 (
    input  logic clk,
    input  logic reset,
    input  logic d,
    output logic q
);
    //Insert code here for 1 bit parallel load register using D Flip Flop
endmodule


////////////////////////////////////////////////
// 18-bit register (parallel load)
////////////////////////////////////////////////
module reg18 (
    input  logic        clk,
    input  logic        reset,
    input  logic [17:0] data_in,
    output logic [17:0] data_out
);
    //Insert code here for 18 bit parallel load register using D Flip Flop
endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
