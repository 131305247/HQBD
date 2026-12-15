`timescale 1ns/1ps

module axi_write_dut #(
   parameter int ADDRESS_WIDTH = 64,
   parameter int ID_WIDTH      = 8,     // physically 8 bits, logical usage restricted to fewer
   parameter int DATA_WIDTH    = 32
)(
   input  logic                      clk,

   // Inputs from the test environment
   input  logic                      aw_valid_in,
   input  logic [ADDRESS_WIDTH-1:0] aw_addr_in,
   input  logic [ID_WIDTH-1:0]      aw_id_in,
   input  logic [2:0]               aw_size_in,
   input  logic [7:0]               aw_len_in,

   input  logic                      w_valid_in,
   input  logic [(DATA_WIDTH/8)-1:0] w_strb_in,

   // Outputs to the monitoring logic
   output logic                      aw_valid_out,
   output logic [ADDRESS_WIDTH-1:0] aw_addr_out,
   output logic [ID_WIDTH-1:0]      aw_id_out,
   output logic [2:0]               aw_size_out,
   output logic [7:0]               aw_len_out,

   output logic                      w_valid_out,
   output logic [(DATA_WIDTH/8)-1:0] w_strb_out
);

   // Pass inputs straight to outputs, unless certain bug conditions apply.
   always_comb begin
      aw_valid_out = aw_valid_in;
      aw_addr_out  = aw_addr_in;
      aw_id_out    = aw_id_in;
      aw_size_out  = aw_size_in;
      aw_len_out   = aw_len_in;
      w_valid_out  = w_valid_in;
      w_strb_out   = w_strb_in;

      //--------------------------------------------------------------------
      // BUG_0: Raise a bit in the address space above the normally permitted
      //        range, prompting an out-of-range address in the monitoring logic.
      //--------------------------------------------------------------------
      `ifdef BUG_0
         if (aw_valid_in) begin
            // Setting bit 40 is valid physically (64-bit bus),
            // but the checker sees bits above 31 as beyond its threshold.
            aw_addr_out[40] = 1'b1;
         end
      `endif

      //--------------------------------------------------------------------
      // BUG_1: Introduce an ID bit that extends beyond the portion
      //        recognized by the monitoring logic.
      //--------------------------------------------------------------------
      `ifdef BUG_1
         if (aw_valid_in) begin
            aw_id_out[5] = 1'b1; 
         end
      `endif

      //--------------------------------------------------------------------
      // BUG_2: Choose a size value that the monitoring logic flags 
      //        as invalid for 32-bit data without narrow burst support.
      //--------------------------------------------------------------------
      `ifdef BUG_2
         if (aw_valid_in) begin
            aw_size_out = 3'd3;
         end
      `endif
   end

endmodule
