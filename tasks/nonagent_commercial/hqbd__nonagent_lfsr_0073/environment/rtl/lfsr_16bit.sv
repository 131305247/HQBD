`timescale 1ns / 1ps

module lfsr_16bit (
    input clock,
    input reset,
    input [15:0] lfsr_seed,
    input sel,  // Selector for NAND or NOR operation (0: NOR for more 0s, 1: NAND for more 1s)
    input dir,  // Direction control (0: LSB to MSB, 1: MSB to LSB)
    input [3:0] weight,  // Weight control signal
    output reg [15:0] lfsr_new

);
  wire q1;
  wire q2;
  wire q3;
  reg [15:0] output_new;
  reg [15:0] lfsr_out;

  assign q1 = lfsr_out[6] ^ lfsr_out[0];
  assign q2 = lfsr_out[5] ^ lfsr_out[0];
  assign q3 = lfsr_out[1] ^ lfsr_out[0];


  always @* begin
    output_new = lfsr_out;  // Default to no change

    if (sel == 0 && dir == 0) begin
      case (weight)
        4'b0000: output_new = lfsr_out;
        4'b0001: output_new = {lfsr_out[15:1], ~(lfsr_out[0] | 1'b1)};
        4'b0010:
        output_new = {output_new[15:2], ~(lfsr_out[1] | lfsr_out[0]), ~(lfsr_out[1] | lfsr_out[0])};
        4'b0011:
        output_new = {
          lfsr_out[15:3],
          ~(lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b0100:
        output_new = {
          output_new[15:4],
          ~(lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b0101:
        output_new = {
          lfsr_out[15:5],
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b0110:
        output_new = {
          output_new[15:6],
          ~(lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b0111:
        output_new = {
          output_new[15:7],
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b1000:
        output_new = {
          output_new[15:8],
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b1001:
        output_new = {
          output_new[15:9],
          ~(lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b1010:
        output_new = {
          output_new[15:10],
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])

        };
        4'b1011:
        output_new = {
          output_new[15:11],
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b1100:
        output_new = {
          output_new[15:12],
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b1101:
        output_new = {
          output_new[15:13],
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b1110:
        output_new = {
          output_new[15:14],
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        4'b1111:
        output_new = {
          output_new[15],
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])

        };
      endcase
    end else if (sel == 0 && dir == 1) begin
      case (weight)
        4'b0000: output_new = lfsr_out;
        4'b0001: output_new = {~(lfsr_out[15] | 1'b0), lfsr_out[14:0]};
        4'b0010:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14]), ~(lfsr_out[15] | lfsr_out[14]), lfsr_out[13:0]
        };
        4'b0011:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13]),

          lfsr_out[12:0]
        };
        4'b0100:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12]),
          lfsr_out[11:0]
        };
        4'b0101:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11]),
          lfsr_out[10:0]
        };
        4'b0110:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10]),
          lfsr_out[9:0]
        };
        4'b0111:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9]),
          lfsr_out[8:0]
        };
        4'b1000:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8]),
          lfsr_out[7:0]
        };
        4'b1001:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7]),
          lfsr_out[6:0]
        };
        4'b1010:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6]),
          lfsr_out[5:0]
        };
        4'b1011:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          lfsr_out[4:0]
        };
        4'b1100:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          lfsr_out[3:0]
        };
        4'b1101:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          lfsr_out[2:0]
        };
        4'b1110:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          lfsr_out[1:0]
        };
        4'b1111:
        output_new = {
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[15] | lfsr_out[14] | lfsr_out[13] | lfsr_out[12] | lfsr_out[11] | lfsr_out[10] | lfsr_out[9] | lfsr_out[8] | lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          lfsr_out[0]
        };
      endcase
    end else if (sel == 1 && dir == 0) begin
      case (weight)
        4'b0000: output_new = lfsr_out;
        4'b0001: output_new = {lfsr_out[15:1], ~(lfsr_out[0] & 1'b1)};
        4'b0010:
        output_new = {output_new[15:2], ~(lfsr_out[1] & lfsr_out[0]), ~(lfsr_out[1] & lfsr_out[0])};
        4'b0011:
        output_new = {
          lfsr_out[15:3],
          ~(lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b0100:
        output_new = {
          output_new[15:4],
          ~(lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b0101:
        output_new = {
          lfsr_out[15:5],
          ~(lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b0110:
        output_new = {
          output_new[15:6],
          ~(lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b0111:
        output_new = {
          output_new[15:7],
          ~(lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b1000:
        output_new = {
          output_new[15:8],
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b1001:
        output_new = {
          output_new[15:9],
          ~(lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b1010:
        output_new = {
          output_new[15:10],
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])

        };
        4'b1011:
        output_new = {
          output_new[15:11],
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b1100:
        output_new = {
          output_new[15:12],
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b1101:
        output_new = {
          output_new[15:13],
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b1110:
        output_new = {
          output_new[15:14],
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])
        };
        4'b1111:
        output_new = {
          output_new[15],
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0]),
          ~(lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1] & lfsr_out[0])

        };
      endcase
    end else if (sel == 1 && dir == 1) begin
      case (weight)
        4'b0000: output_new = lfsr_out;
        4'b0001: output_new = {~(lfsr_out[15] & 1'b0), lfsr_out[14:0]};
        4'b0010:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14]), ~(lfsr_out[15] & lfsr_out[14]), lfsr_out[13:0]
        };
        4'b0011:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13]),

          lfsr_out[12:0]
        };
        4'b0100:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12]),
          lfsr_out[11:0]
        };
        4'b0101:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11]),
          lfsr_out[10:0]
        };
        4'b0110:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10]),
          lfsr_out[9:0]
        };
        4'b0111:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9]),
          lfsr_out[8:0]
        };
        4'b1000:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8]),
          lfsr_out[7:0]
        };
        4'b1001:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7]),
          lfsr_out[6:0]
        };
        4'b1010:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6]),
          lfsr_out[5:0]
        };
        4'b1011:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          lfsr_out[4:0]
        };
        4'b1100:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          lfsr_out[3:0]
        };
        4'b1101:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          lfsr_out[2:0]
        };
        4'b1110:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          lfsr_out[1:0]
        };
        4'b1111:
        output_new = {
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[15] & lfsr_out[14] & lfsr_out[13] & lfsr_out[12] & lfsr_out[11] & lfsr_out[10] & lfsr_out[9] & lfsr_out[8] & lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          lfsr_out[0]
        };
      endcase
    end
  end

  always @(posedge clock or posedge reset) begin

    if (reset) begin
      lfsr_out <= lfsr_seed;  // Load seed on reset
      lfsr_new <= lfsr_seed;
    end else begin

      lfsr_out <= {
        lfsr_out[0],
        lfsr_out[15],
        q1,
        q2,
        lfsr_out[12],
        lfsr_out[11],
        lfsr_out[10],
        q3,
        lfsr_out[8],
        lfsr_out[7],
        lfsr_out[6],
        lfsr_out[5],
        lfsr_out[4],
        lfsr_out[3],
        lfsr_out[2],
        lfsr_out[1]
      };
      lfsr_new <= output_new;

    end
  end
endmodule