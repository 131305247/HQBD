module decoder_8b10b (
    input  logic        clk_in,             // Clock signal, triggers on rising edge
    input  logic        reset_in,           // Reset signal, active high
    input  logic        control_in,         // Control symbol indicator: HIGH for control, LOW for data
    input  logic [9:0]  decoder_in,         // 10-bit encoded input
    input  logic        decoder_valid_in,   // Input valid signal, active high
    output logic [7:0]  decoder_out,        // 8-bit decoded output
    output logic        decoder_valid_out,  // Output valid signal, active high
    output logic        control_out         // Control symbol output, active high for control words
);

    logic [9:0] s_in_10b_reg;  
    logic [7:0] s_decoder_out; 
    logic s_control_out;
    logic [7:0] decoder_data_out;
    logic control_data_out;    
    logic decoder_control_valid;    
    logic decoder_data_valid;    
    logic a,b,c,d,e,i,f,g,h,j;  
    logic w_aeqb, w_ceqd, w_p22, w_p13, w_p31;
    logic eeqi, c_d_e_i, cn_dn_en_in;
    logic w_p22_a_c_eeqi, w_p22_an_cn_eeqi;
    logic w_p22_b_c_eeqi, w_p22_bn_cn_eeqi, an_bn_en_in;
    logic a_b_e_i, w_p13_d_e_i, w_p13_in, w_p13_en, w_p31_i;
    logic w_or12_1, w_or12_2, w_or12_3, w_or12_4, w_or12_5, w_or12_6, w_or12_7;
    logic A, B, C, D, E;
    logic K, F, G, H, K28p, w_ka, w_kb, w_kc;

    function automatic [8:0] decode_8b10b(input logic [9:0] in);
        case (in)
	`ifndef BUG_0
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
	`else
            10'b0011110100, 10'b1100001011: decode_8b10b = {1'b1, 8'hCC};
            10'b0011110010, 10'b1100001101: decode_8b10b = {1'b1, 8'h99};
            10'b0011111000, 10'b1100000111: decode_8b10b = {1'b1, 8'h00};
            10'b1110101000, 10'b0001010111: decode_8b10b = {1'b1, 8'h01};
            10'b1101101000, 10'b0010010111: decode_8b10b = {1'b1, 8'hFF};
            10'b1011101000, 10'b0100010111: decode_8b10b = {1'b1, 8'hFE};
            10'b0111101000, 10'b1000010111: decode_8b10b = {1'b1, 8'hF0};
            10'b0011111001, 10'b1100000110: decode_8b10b = {1'b1, 8'h12};
            10'b0011110101, 10'b1100001010: decode_8b10b = {1'b1, 8'h34};
            10'b0011110011, 10'b1100001100: decode_8b10b = {1'b1, 8'h56};
            10'b0011111010, 10'b1100000101: decode_8b10b = {1'b1, 8'h89};
            10'b0011110110, 10'b1100001001: decode_8b10b = {1'b1, 8'hDD};
        `endif
            default: decode_8b10b = {1'b0, 8'b00000000};
        endcase
    endfunction

    always_comb begin
        {s_control_out, s_decoder_out} = decode_8b10b(s_in_10b_reg);  
    end

    always @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            s_in_10b_reg <= 10'b0000000000;
            decoder_control_valid <= 1'b0;
        end else if (decoder_valid_in) begin
	`ifndef BUG_1
            s_in_10b_reg <= decoder_in;  
	`else
            s_in_10b_reg <= 'd0;  
        `endif
            decoder_control_valid <= 1'b1;  
        end else begin
            decoder_control_valid <= 1'b0;
        end
    end

`ifndef BUG_2
    assign {a,b,c,d,e,i,f,g,h,j} = decoder_in[9:0];
`else
    assign {a,b,c,d,e,i,f,g,h,j} = ~decoder_in[9:0];
`endif
    
`ifndef BUG_3
    assign K28p = ! (c | d | e | i);
`else
    assign K28p =  (c | d | e | i);
`endif
    assign F = (j & !f & (h | !g | K28p)) | (f & !j & (!h | g | !K28p)) | (K28p & g & h) | (!K28p & !g & !h);
    assign G = (j & !f & (h | !g | !K28p)) | (f & !j & (!h | g |K28p)) | (!K28p & g & h) | (K28p & !g & !h);
    assign H = ((j ^ h) & ! ((!f & g & !h & j & !K28p) | (!f & g & h & !j & K28p) | (f & !g & !h & j & !K28p) | (f & !g & h & !j & K28p))) | (!f & g & h & j) | (f & !g & !h & !j);
    
    assign w_aeqb = (a & b) | (!a & !b);
    assign w_ceqd = (c & d) | (!c & !d);
    assign w_p22 = (a & b & !c & !d) | (c & d & !a & !b) | ( !w_aeqb & !w_ceqd);
    assign w_p13 = ( !w_aeqb & !c & !d) | ( !w_ceqd & !a & !b);
    assign w_p31 = ( !w_aeqb & c & d) | ( !w_ceqd & a & b);
    
    assign eeqi = (e == i);
    assign w_p22_a_c_eeqi = w_p22 & a & c & eeqi;
    assign w_p22_an_cn_eeqi = w_p22 & !a & !c & eeqi;
    assign cn_dn_en_in = (!c & !d & !e & !i);
    assign c_d_e_i = (c & d & e & i);
    assign w_ka = c_d_e_i | cn_dn_en_in;
    assign w_kb = w_p13 & (!e & i & g & h & j);
    assign w_kc = w_p31 & (e & !i & !g & !h & !j);
    assign K = w_ka | w_kb | w_kc;
    assign w_p22_b_c_eeqi = w_p22 & b & c & eeqi;
    assign w_p22_bn_cn_eeqi = w_p22 & !b & !c & eeqi;
    assign an_bn_en_in = !a & !b & !e & !i;
    assign a_b_e_i = a & b & e & i;
    assign w_p13_d_e_i = w_p13 & d & e & i;
    assign w_p13_in = w_p13 & !i;
    assign w_p13_en = w_p13 & !e;
    assign w_p31_i = w_p31 & i;

    assign w_or12_1 = w_p22_an_cn_eeqi | w_p13_en;
    assign w_or12_2 = a_b_e_i | cn_dn_en_in | w_p31_i;
    assign w_or12_3 = w_p31_i | w_p22_b_c_eeqi | w_p13_d_e_i;
    assign w_or12_4 = w_p22_a_c_eeqi | w_p13_en;
    assign w_or12_5 = w_p13_en | cn_dn_en_in | an_bn_en_in;
    assign w_or12_6 = w_p22_an_cn_eeqi | w_p13_in;
    assign w_or12_7 = w_p13_d_e_i | w_p22_bn_cn_eeqi;
    
`ifndef BUG_4
    assign A = a ^ (w_or12_7 | w_or12_1 | w_or12_2);
    assign B = b ^ (w_or12_2 | w_or12_3 | w_or12_4);
    assign C = c ^ (w_or12_1 | w_or12_3 | w_or12_5);
    assign D = d ^ (w_or12_2 | w_or12_4 | w_or12_7);
    assign E = e ^ (w_or12_5 | w_or12_6 | w_or12_7);
`else
    assign A = a & (w_or12_7 | w_or12_1 & w_or12_2);
    assign B = b & (w_or12_2 & w_or12_3 | w_or12_4);
    assign C = c & (w_or12_1 | w_or12_3 & w_or12_5);
    assign D = d & (w_or12_2 | w_or12_4 );
    assign E = e & (w_or12_5 & w_or12_6 & w_or12_7);
`endif

    always @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            control_data_out <= 0; 
            decoder_data_out <= 8'b0;
            decoder_data_valid <= 0; 
        end else begin
            control_data_out <= K; 
`ifndef BUG_5
            decoder_data_out <= { H, G, F, E, D, C, B, A };
`else
            decoder_data_out <= { A, B, C, D, E, F, G, H };
`endif
            decoder_data_valid <= decoder_valid_in;
        end
    end

    assign decoder_out = (control_in) ? s_decoder_out  : decoder_data_out;
    assign control_out = (control_in) ? s_control_out  : control_data_out;
    assign decoder_valid_out = (control_in) ? decoder_control_valid  : decoder_data_valid;

endmodule

