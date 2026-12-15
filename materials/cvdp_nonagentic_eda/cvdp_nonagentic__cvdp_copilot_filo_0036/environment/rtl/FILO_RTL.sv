module FILO_RTL #(
    parameter DATA_WIDTH = 8,
    parameter FILO_DEPTH = 16
) (
    input logic clk,
    input logic reset,
    input logic push,
    input logic pop,
    input logic [DATA_WIDTH-1:0] data_in,
    output logic [DATA_WIDTH-1:0] data_out,
    output logic full,
    output logic empty
);

  // Internal signals
  logic [DATA_WIDTH-1:0] stack_mem[0:FILO_DEPTH-1];
  logic [$clog2(FILO_DEPTH)-1:0] top;
  logic [DATA_WIDTH-1:0] data_reg;

  // Stack memory and status management
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      top   <= 0;
      full  <= 0;
      empty <= 1;
    end else begin
      if (push && !full) begin
        stack_mem[top] <= data_in;
        top <= top + 1;
        empty <= 0;  

        // Correct full flag update
        if (top + 1 == FILO_DEPTH) begin
          full <= 1;
        end else begin
          full <= 0;
        end

      end else if (pop && !empty) begin
        top <= top - 1;
        data_reg <= stack_mem[top-1];
        full <= 0;  

        if (top - 1 == 0) begin
          empty <= 1;
        end else begin
          empty <= 0;
        end
      end
    end
  end

  // Output assignments
  assign data_out = data_reg;

endmodule