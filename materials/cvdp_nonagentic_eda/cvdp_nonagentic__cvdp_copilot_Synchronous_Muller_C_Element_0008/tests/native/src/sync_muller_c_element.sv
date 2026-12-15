module sync_muller_c_element #(
  parameter NUM_INPUT  = 5, // Number of input signals
  parameter PIPE_DEPTH = 4  // Number of pipeline stages
) (
  input  logic                  clk   , // Clock signal
  input  logic                  srst  , // Synchronous reset signal
  input  logic                  clr   , // Clear pipeline and output
  input  logic                  clk_en, // Clock enable signal
  input  logic  [NUM_INPUT-1:0] inp   , // Input signals (NUM_INPUT-width vector)
  output logic                  out     // Output signal
);

  // Pipeline to store intermediate states of inputs
  logic [(PIPE_DEPTH*NUM_INPUT)-1:0] pipe; 
  genvar i;

  // Generate block for pipeline implementation
  generate
    for (i = 0; i < PIPE_DEPTH; i = i + 1) begin : pipeline_stage
      always_ff @(posedge clk) begin
      `ifndef BUG_0
        if (srst | clr) begin
      `else
        if (srst) begin
      `endif
          // Reset the pipeline stage
          pipe[i*NUM_INPUT+:NUM_INPUT] <= '0;
        end
        else if (clk_en) begin
          if (i == 0) begin
            // Load inputs into the first stage of the pipeline
            pipe[i*NUM_INPUT+:NUM_INPUT] <= inp;
          end
          else begin
            // Shift data from the previous stage to the current stage
          `ifndef BUG_1
            pipe[i*NUM_INPUT+:NUM_INPUT] <= pipe[(i-1)*NUM_INPUT+:NUM_INPUT];
          `else 
            pipe[i*NUM_INPUT+:NUM_INPUT] <= pipe[(i)*NUM_INPUT+:NUM_INPUT];
          `endif
          end
        end
      end
    end
  endgenerate

  // Always block to compute the output signal
  always_ff @(posedge clk) begin
    `ifndef BUG_0
      if (srst | clr) begin
    `else
      if (srst) begin
    `endif
      // Reset the output signal
      out <= 1'b0;
    end
    else if (clk_en) begin
      // Output logic: High if all inputs in the last pipeline stage are high
      // Low if all inputs in the last pipeline stage are low

      if (&pipe[(PIPE_DEPTH-1)*NUM_INPUT+:NUM_INPUT]) begin
      `ifndef BUG_2
        out <= 1'b1; 
      `else
        out <= 1'b0; 
      `endif
      end
      else if (!(|pipe[(PIPE_DEPTH-1)*NUM_INPUT+:NUM_INPUT])) begin
      `ifndef BUG_2
        out <= 1'b0; 
      `else
        out <= 1'b1; 
      `endif
      end
    end
  end

endmodule
