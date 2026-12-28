`timescale 1ns/1ps

module encrypt_module (
    input logic clk,
    input logic resetn,
    input logic [31:0] data_in,
    input logic valid,
    output logic [31:0] data_out
);

    logic [31:0] state;

    // Fixed key (Example Key: 128-bit)
    localparam logic [127:0] FIXED_KEY = 128'h2B7E151628AED2A6ABF7158809CF4F3C;

    
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn)
            state <= 0;
        else if (valid)
        `ifndef BUG_2
            state <= data_in ^ FIXED_KEY; // Simple XOR transformation 
        `else
            state <= 32'hA5A5A5A5 ^ FIXED_KEY; // BUG_2
        `endif
    end

    assign data_out = state;

endmodule
