Complete the given partial SystemVerilog RTL code for the `pipeline_mac` module,  a parameterized 2-stage Multiply-Accumulate (MAC) unit that takes a continuous stream of data as an input. The active-high input valid signal (`valid_i`) indicates the valid input data. Both `valid_i` and data inputs (`multiplicand` and `multiplier`, each `DWIDTH` wide) are synchronous to the rising clock edge. If for some reason  `valid_i`  signal goes low for certain number of cycles then during these low periods, the MAC module should hold its current state, and no new data should be processed. In the first stage, multiplication takes 1 clock cycle, followed by accumulation in the second stage, which also takes 1 cycle. After `N` valid inputs, the final accumulated result is output for one clock cycle, with `valid_out` also asserting high for that cycle. The first output becomes valid after N+1 clock cycles and subsequent outputs become valid every N cycles. Ensure the accumulator's bit width is sufficient to handle potential overflow, precisely matching the bit width required for the maximum expected value. The module operates with a positive edge-triggered clock and an active-low asynchronous reset (`rstn`), which clears all outputs to zero when it is low. The MAC operation starts fresh after the reset is set to high. The MAC operation is defined as: `accumulator = accumulator + (multiplicand × multiplier)`.


Partial code:
```verilog
module pipeline_mac #(
    parameter DWIDTH = 16,  // Bit width for multiplicand and multiplier
    parameter N      = 4    // Number of data points to accumulate over
) (
    clk,
    rstn,
    multiplicand,
    multiplier,
    valid_i,
    result,
    valid_out
);
  // ----------------------------------------
  // - Local parameter definition
  // ----------------------------------------
  
      //Insert code here to calculate parameter DWIDTH_ACCUMULATOR to handle the result bit width to avoid overflow.

  // ----------------------------------------
  // - Interface Definitions
  // ----------------------------------------
  input logic clk;                                // Clock signal
  input logic rstn;                               // Active low reset signal
  input logic [DWIDTH-1:0] multiplicand;          // Input multiplicand
  input logic [DWIDTH-1:0] multiplier;            // Input multiplier
  input logic valid_i;                            // Input valid signal
  output logic [DWIDTH_ACCUMULATOR-1:0] result;   // Accumulated result output
  output logic valid_out;                         // Output valid signal, indicates when result is ready

  // ----------------------------------------
  // - Internal signals
  // ----------------------------------------
  logic [DWIDTH_ACCUMULATOR-1:0] mult_result_reg;    // Register to store intermediate multiplication result
  logic [DWIDTH_ACCUMULATOR-1:0] accumulation_reg;   // Register to store accumulated result
  logic [$clog2(N):0] counter;                       // Counter to track the number of accumulations
  logic [$clog2(N):0] counter_reg;                   // Register to hold the value of the counter
  logic count_rst, accumulator_rst;                  // Reset signals for counter and accumulator
  logic valid_out_s0,valid_out_s1,valid_out_s2;      // Intermediate Signals indicating that the valid output is ready
  logic valid_i_s1;                                  // Intermediate Signals indicating input valid signal
  // ----------------------------------------
  // - Procedural blocks
  // ----------------------------------------

  // Stage 1 of the pipeline: Perform multiplication
  always @(posedge clk or negedge rstn) begin
   
     // Insert code here

  end

  // Stage 2 of the pipeline: Accumulation logic
  always @(posedge clk or negedge rstn) begin
  
     // Insert code here

  end

  // N-bit counter to track the number of accumulations
  always @(posedge clk or negedge rstn) begin
   
     // Insert code here

  end

  // Register valid output for 2-stage pipeline
  always @(posedge clk or negedge rstn) begin
  
     // Insert code here

  end

  // ----------------------------------------
  // - Combinational Assignments
  // ----------------------------------------
  assign counter = count_rst ? 'b1 : (valid_i & rstn ? (counter_reg + 'd1) : counter_reg);  // Increment counter on valid input
  assign valid_out_s0 = (counter_reg == N-1);    // Assert valid_out_s0 when N accumulations are done
  assign count_rst = valid_out_s1;                  // Reset counter after N accumulations
  assign accumulator_rst = valid_out_s1;            // Reset accumulator after N accumulations
  assign result = accumulation_reg;              // Output final result assignment
  assign valid_out = valid_out_s1 & ~valid_out_s2; // Valid_out signal generation by detecting posedge of previous stages of valid out

endmodule : pipeline_mac

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
