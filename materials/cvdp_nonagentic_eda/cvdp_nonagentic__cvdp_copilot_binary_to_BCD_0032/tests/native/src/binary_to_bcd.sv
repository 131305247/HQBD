`timescale 1ns / 1ps

module binary_to_bcd (
    input logic [7:0] binary_in,  // 8-bit binary input
    output logic [11:0] bcd_out  // 12-bit BCD output (3 digits)
);

  // Intermediate shift register to hold binary and BCD values
  logic [19:0] shift_reg;  // 20-bit register: 12 for BCD + 8 for binary input
  integer i;

  always @(*) begin
    // Step 1: Initialize the shift register
`ifndef BUG_0
    shift_reg = {12'd0, binary_in};  // Concatenate 12 zeros and binary input
`else
    shift_reg = {binary_in, 12'd0};  // Incorrect placement of binary input
`endif

    // Step 2: Perform the Double Dabble process
    for (i = 0; i < 8; i = i + 1) begin

      // BCD Adjustment Logic
`ifndef BUG_1
      if (shift_reg[11:8] >= 5) shift_reg[11:8] = shift_reg[11:8] + 3;
      if (shift_reg[15:12] >= 5) shift_reg[15:12] = shift_reg[15:12] + 3;
      if (shift_reg[19:16] >= 5) shift_reg[19:16] = shift_reg[19:16] + 3;
`else
      // Bug: Missing BCD adjustment, causing incorrect output
`endif

      // Shift left by 1 bit, shifting in a zero at the LSB
`ifndef BUG_2
      shift_reg = shift_reg << 1;
`else
      shift_reg = {1'b0, shift_reg[19:1]};  // Incorrect right shift instead of left shift
`endif
    end

    // Step 3: Assign the upper 12 bits of the shift register to BCD output
`ifndef BUG_3
    bcd_out = shift_reg[19:8];  // Correct extraction of BCD output
`else
    bcd_out = shift_reg[15:4];  // Bug: Extracting wrong bits
`endif
  end

endmodule
