module reverse_bits(
    input [31:0] num_in,
    output [31:0] num_out
);
    // Using a generate block to reverse the bits
    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : bit_reverse
            `ifdef BUG_0
                assign num_out[31-i] = num_in[31];
            `elsif BUG_1 
                assign num_out[31 - i] = num_in[31-i];
            `else
                assign num_out[i] = num_in[31 - i];
            `endif
        end
    endgenerate
endmodule
