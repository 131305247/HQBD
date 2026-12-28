`timescale 1ns/1ps

module axi_stream_basic #(
    parameter int DATA_WIDTH  = 8,
    parameter int ID_WIDTH    = 4,
    parameter int USER_WIDTH  = 2
)(
    input  logic                     clk,

    // AXI-Stream inputs
    input  logic                     ready_in,
    input  logic                     valid_in,
    input  logic                     last_in,
    input  logic [DATA_WIDTH-1:0]   data_in,
    input  logic [(DATA_WIDTH/8)-1:0] strobe_in,
    input  logic [ID_WIDTH-1:0]     id_in,
    input  logic [USER_WIDTH-1:0]   user_in,

    // AXI-Stream outputs
    output logic                     ready_out,
    output logic                     valid_out,
    output logic                     last_out,
    output logic [DATA_WIDTH-1:0]   data_out,
    output logic [(DATA_WIDTH/8)-1:0] strobe_out,
    output logic [ID_WIDTH-1:0]     id_out,
    output logic [USER_WIDTH-1:0]   user_out
);

   // ------------------------------------------------------------------
   // By default, signals from the input side flow directly to outputs.
   // If certain conditions (bug macros) are enabled, corresponding
   // changes are made to reflect potential protocol issues.
   // ------------------------------------------------------------------
   always_comb begin
      ready_out  = ready_in;
      valid_out  = valid_in;
      last_out   = last_in;
      data_out   = data_in;
      strobe_out = strobe_in;
      id_out     = id_in;
      user_out   = user_in;

      //----------------------------------------------------------------
      // BUG_0 introduces an intentional data alteration when
      // the module sees specific inputs in scenario #2:
      //  (data_in = 0x55, valid_in=1, ready_in=0).
      // This leads to a "data changed without transaction" issue
      // in the protocol checker for that scenario only.
      //----------------------------------------------------------------
      `ifdef BUG_0
         if (valid_in && !ready_in && (data_in == 8'h55)) begin
            data_out = data_in ^ 8'hAA;
         end
      `endif

      //----------------------------------------------------------------
      // BUG_1 takes effect after a particular simulation time (140 ns)
      // if valid_in is high. This forces valid_out to drop, causing
      // exactly one handshake violation in scenario #4 of the testbench.
      //----------------------------------------------------------------
      `ifdef BUG_1
         if ($realtime >= 140 && valid_in) begin
            valid_out = 1'b0;
         end
      `endif

   end

endmodule
