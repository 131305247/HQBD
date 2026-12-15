`timescale 1ns / 1ps

module lfsr_8bit (
    input logic clock,
    input logic reset,
    input logic [7:0] lfsr_seed,
    input logic sel,  // Selector for NAND or NOR operation (0: NOR for more 0s, 1: NAND for more 1s)
    input logic dir,  // Direction control (0: LSB to MSB, 1: MSB to LSB)
    input logic [2:0] weight,  // Weight control signal
    output logic [7:0] lfsr_new
);

  // Internal registers
  logic [7:0] lfsr_out;
  logic [7:0] output_new;

  // Primitive polynomial for 8-bit LFSR with Galois configuration: x^8 + x^6 + x^5 + x + 1

  assign q1 = lfsr_out[6] ^ lfsr_out[0];
  assign q2 = lfsr_out[5] ^ lfsr_out[0];
  assign q3 = lfsr_out[1] ^ lfsr_out[0];


  always @(*) begin
`ifndef BUG_0
    output_new = lfsr_out;  // Default to no change
`else
    output_new = 8'b00000000; // Bug: Always assigning 0
`endif

    // Apply feedback logic based on the selected direction and NAND/NOR operation
     if (sel == 0 && dir == 0) begin  // LSB to MSB, NOR
      case (weight)
        3'b000: output_new = lfsr_out;  // No change
        3'b001: output_new = {lfsr_out[7:1], ~(lfsr_out[0] | 1'b1)};
        3'b010:
        output_new = {output_new[7:2], ~(lfsr_out[1] | lfsr_out[0]), ~(lfsr_out[1] | lfsr_out[0])};
        3'b011:
        output_new = {
          lfsr_out[7:3],
          ~(lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        3'b100:
        output_new = {
          output_new[7:4],
          ~(lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        3'b101:
        output_new = {
          lfsr_out[7:5],
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
        3'b110:
        output_new = {
          output_new[7:6],
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2])
        };
        3'b111:
        output_new = {
          output_new[7],
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0]),
          ~(lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1] | lfsr_out[0])
        };
      endcase
    end else if (sel == 0 && dir == 1) begin  // MSB to LSB, NOR
      case (weight)
        3'b000: output_new = lfsr_out;  // No change
        3'b001: output_new = {~(lfsr_out[7] | 1'b0), lfsr_out[7:1]};
        3'b010:
        output_new = {~(lfsr_out[7] | lfsr_out[6]), ~(lfsr_out[7] | lfsr_out[6]), lfsr_out[7:2]};
        3'b011:
        output_new = {
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5]),
          lfsr_out[7:3]
        };
        3'b100:
        output_new = {
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4]),
          lfsr_out[7:4]
        };
        3'b101:
        output_new = {
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3]),
          lfsr_out[7:5]
        };
        3'b110:
        output_new = {
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2]),
          lfsr_out[7:6]
        };
        3'b111:
        output_new = {
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          ~(lfsr_out[7] | lfsr_out[6] | lfsr_out[5] | lfsr_out[4] | lfsr_out[3] | lfsr_out[2] | lfsr_out[1]),
          lfsr_out[7]
        };
      endcase
    end else if (sel == 1 && dir == 0) begin  // LSB to MSB, NAND
      case (weight)
        3'b000: output_new = lfsr_out;  // No change
        3'b001: output_new = {lfsr_out[7:1], ~(lfsr_out[7])};
        3'b010:
        output_new = {lfsr_out[7:2], ~(lfsr_out[7] & lfsr_out[6]), ~(lfsr_out[7] & lfsr_out[6])};
        3'b011:
        output_new = {
          lfsr_out[7:3],
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5])

        };
        3'b100:
        output_new = {
          lfsr_out[7:4],
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4])

        };
        3'b101:
        output_new = {
          lfsr_out[7:5],
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3])

        };
        3'b110:
        output_new = {
          lfsr_out[7:6],
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2])


        };
        3'b111:
        output_new = {
          lfsr_out[7],
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1])

        };
      endcase
    end else if (sel == 1 && dir == 1) begin  // MSB to LSB, NOR
      case (weight)
        3'b000: output_new = lfsr_out;  // No change
        3'b001: output_new = {~(lfsr_out[7] & 1'b0), lfsr_out[7:1]};
        3'b010:
        output_new = {~(lfsr_out[7] & lfsr_out[6]), ~(lfsr_out[7] & lfsr_out[6]), lfsr_out[7:2]};
        3'b011:
        output_new = {
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5]),
          lfsr_out[7:3]
        };
        3'b100:
        output_new = {
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4]),
          lfsr_out[7:4]
        };
        3'b101:
        output_new = {
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3]),
          lfsr_out[7:5]
        };
        3'b110:
        output_new = {
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2]),
          lfsr_out[7:6]
        };
        3'b111:
        output_new = {
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          ~(lfsr_out[7] & lfsr_out[6] & lfsr_out[5] & lfsr_out[4] & lfsr_out[3] & lfsr_out[2] & lfsr_out[1]),
          lfsr_out[7]
        };
      endcase
    end
  end

  // Sequential logic to shift and update LFSR output
  always @(posedge clock or posedge reset) begin
`ifndef BUG_1
    if (reset) begin
      lfsr_out <= lfsr_seed;  // Load seed on reset
`else
    if (reset) begin
      lfsr_out <= 8'b00000000; // Bug: Reset forces all bits to zero instead of using seed
    end
`endif
    end 
    else begin
`ifndef BUG_2
      lfsr_out <= {lfsr_out[0], lfsr_out[7], q1, q2, lfsr_out[4], lfsr_out[3], lfsr_out[2], q3};
      lfsr_new <= output_new;
`else
      lfsr_out <= 8'b00000000; // Bug: Incorrect shift pattern
      lfsr_new <= 8'b00000000; 
`endif
     
    end
  end

  
endmodule
