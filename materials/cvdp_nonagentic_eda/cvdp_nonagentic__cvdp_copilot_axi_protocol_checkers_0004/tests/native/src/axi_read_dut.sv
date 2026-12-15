`timescale 1ns/1ps

module axi_read_dut #(
   parameter int ADDRESS_PHYS_WIDTH = 16,
   parameter int ID_PHYS_WIDTH      = 8
)(
   input  logic                     clk,

   // Inputs coming from the testbench
   input  logic                     ar_valid_in,
   input  logic [ADDRESS_PHYS_WIDTH-1:0] ar_addr_in,
   input  logic [ID_PHYS_WIDTH-1:0]      ar_id_in,
   input  logic [2:0]               ar_size_in,
   input  logic [7:0]               ar_len_in,

   // Outputs that the monitoring logic will observe
   output logic                     ar_valid_out,
   output logic [ADDRESS_PHYS_WIDTH-1:0] ar_addr_out,
   output logic [ID_PHYS_WIDTH-1:0]      ar_id_out,
   output logic [2:0]               ar_size_out,
   output logic [7:0]               ar_len_out
);

   // By default, pass input signals unaltered to outputs.
   // If certain defines are set, corresponding signals
   // will be intentionally adjusted to introduce protocol issues.
   always_comb begin
      ar_valid_out = ar_valid_in;
      ar_addr_out  = ar_addr_in;
      ar_id_out    = ar_id_in;
      ar_size_out  = ar_size_in;
      ar_len_out   = ar_len_in;

      //-----------------------------------------------------
      // BUG_0: Cause an address bit beyond the intended range
      //        to be set high if ar_valid_in is active.
      //-----------------------------------------------------
      `ifdef BUG_0
         if (ar_valid_in) begin
            // This flips a bit that is above the typical range
            // the monitoring logic will consider valid.
            ar_addr_out[10] = 1'b1;
         end
      `endif

      //-----------------------------------------------------
      // BUG_1: Introduce an ID bit that is above the typical
      //        limit recognized by the checker.
      //-----------------------------------------------------
      `ifdef BUG_1
         if (ar_valid_in) begin
            // Setting bit 6 ensures the ID extends beyond
            // the recognized logical width.
            ar_id_out[6] = 1'b1;
         end
      `endif

      //-----------------------------------------------------
      // BUG_2: Modify the read length register to trigger
      //        an AXI3 length violation in the monitoring logic.
      //-----------------------------------------------------
      `ifdef BUG_2
         if (ar_valid_in) begin
            // Force one of the upper bits in ar_len to 1
            // so the AXI3 overhead bits check fails.
            ar_len_out[5] = 1'b1;
         end
      `endif
   end

endmodule
