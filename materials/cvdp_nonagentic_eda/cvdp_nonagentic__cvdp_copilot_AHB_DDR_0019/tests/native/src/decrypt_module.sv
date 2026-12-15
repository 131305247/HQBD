`timescale 1ns/1ps

module decrypt_module (
    input logic clk,
    input logic resetn,
    input logic [31:0] data_in,
    input logic valid,
    output logic [31:0] data_out
);

    logic [31:0] state;

    // Fixed Key (Example Key: 128-bit)
    localparam logic [127:0] FIXED_KEY = 128'h2B7E151628AED2A6ABF7158809CF4F3C;
    
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn)
            state <= 0;
        else if (valid)
        `ifndef BUG_3
            state <= data_in ^ FIXED_KEY; // XOR with the same key reverses encryption
        `else
            state <= data_in ^ data_in; // BUG_3
        `endif
    end

    assign data_out = state;

endmodule
