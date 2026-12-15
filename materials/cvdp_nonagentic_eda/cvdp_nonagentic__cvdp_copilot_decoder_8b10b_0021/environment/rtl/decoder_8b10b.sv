module decoder_8b10b (
    input  logic        clk_in,       // trigger on rising edge
    input  logic        reset_in,     // reset_in, assert HI
    input  logic [9:0]  decoder_in,   // 10bit input
    output logic [7:0]  decoder_out,  // 8bit decoded output
    output logic        control_out   // control char, assert HI for control words
);

    logic [9:0] s_in_10b_reg;  
    logic [7:0] s_decoder_out; 
    logic       s_control_out;       

    function automatic [8:0] decode_8b10b(input logic [9:0] in);
        case (in)
            // recognized patterns => top bit=1 (control_out), plus 8-bit code
            10'b0011110100, 10'b1100001011: decode_8b10b = {1'b1, 8'h1C};
            10'b0011110010, 10'b1100001101: decode_8b10b = {1'b1, 8'h9C};
            10'b0011111000, 10'b1100000111: decode_8b10b = {1'b1, 8'hFC};
            10'b1110101000, 10'b0001010111: decode_8b10b = {1'b1, 8'hF7};
            10'b1101101000, 10'b0010010111: decode_8b10b = {1'b1, 8'hFB};
            10'b1011101000, 10'b0100010111: decode_8b10b = {1'b1, 8'hFD};
            10'b0111101000, 10'b1000010111: decode_8b10b = {1'b1, 8'hFE};
            10'b0011111001, 10'b1100000110: decode_8b10b = {1'b1, 8'h3C};
            10'b0011110101, 10'b1100001010: decode_8b10b = {1'b1, 8'h5C};
            10'b0011110011, 10'b1100001100: decode_8b10b = {1'b1, 8'h7C};
            10'b0011111010, 10'b1100000101: decode_8b10b = {1'b1, 8'hBC};
            10'b0011110110, 10'b1100001001: decode_8b10b = {1'b1, 8'hDC};

            // unrecognized pattern => top bit=0 (control_out=0), decoded=0
            default: decode_8b10b = {1'b0, 8'b00000000};
        endcase
    endfunction

    always_comb begin
        {s_control_out, s_decoder_out} = decode_8b10b(s_in_10b_reg);
    end

    always_ff @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            s_in_10b_reg <= 10'b0000000000;
        end 
        else begin
            s_in_10b_reg <= decoder_in;
        end
    end

    assign decoder_out = s_decoder_out;
    assign control_out = s_control_out;
endmodule