module encoder_8b10b (
    input  logic        clk_in,       // trigger on rising edge
    input  logic        reset_in,     // reset_in, assert HI
    input  logic        control_in,   // control char, assert HI for control words
    input  logic [7:0]  encoder_in,   // 8bit input
    output logic        disparity_out,// running disparity_out: HI = +1, LO = 0
    output logic [9:0]  encoder_out   // 10bit codeword output
);

    typedef enum logic [1:0] {RD_MINUS, RD_PLUS} t_state_type;
    t_state_type s_RunDisp;

    logic [31:0] c_disPar_6b = 32'b11101000100000011000000110010111;
    logic [7:0]  c_disPar_4b = 8'b10001001;
    logic        s_dpTrack;
    logic [7:0]  s_in_8b_reg;
    logic        s_ctrl_reg;
    logic [2:0]  s_ind3b;
    logic        s_dP4bit;
    logic [4:0]  s_ind5b;
    logic        s_dP6bit;

    assign s_ind3b       = s_in_8b_reg[7:5];
    assign s_dP4bit      = c_disPar_4b[s_ind3b];
    assign s_ind5b       = s_in_8b_reg[4:0];
    assign s_dP6bit      = c_disPar_6b[s_ind5b];
    assign disparity_out = s_dpTrack;

    always_comb begin
        logic [9:0] v_ctrl_code;

        if (s_ctrl_reg == 1'b1) begin
            case (s_in_8b_reg)
                8'h1C: v_ctrl_code = (10'b0011110100);
                8'h3C: v_ctrl_code = (10'b0011111001);
                8'h5C: v_ctrl_code = (10'b0011110101);
                8'h7C: v_ctrl_code = (10'b0011110011);
                8'h9C: v_ctrl_code = (10'b0011110010);
                8'hBC: v_ctrl_code = (10'b0011111010);
                8'hDC: v_ctrl_code = (10'b0011110110);
                8'hFC: v_ctrl_code = (10'b0011111000);
                8'hF7: v_ctrl_code = (10'b1110101000);
                8'hFB: v_ctrl_code = (10'b1101101000);
                8'hFD: v_ctrl_code = (10'b1011101000);
                8'hFE: v_ctrl_code = (10'b0111101000);
                default: v_ctrl_code = (10'b0000000000);
            endcase

            if (s_RunDisp == RD_MINUS) begin
                encoder_out = v_ctrl_code;
                s_dpTrack   = 1'b0;
            end else begin
                encoder_out = ~v_ctrl_code;
                s_dpTrack   = 1'b1;
            end
        end else begin
            encoder_out = 10'b0000000000;
            v_ctrl_code = 10'b0;
            s_dpTrack   = 1'b0;
        end
    end

    always_ff @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            s_RunDisp <= RD_MINUS;
        end else begin
            if ((s_in_8b_reg[1:0] != 2'b00) && (s_ctrl_reg == 1'b1)) begin
                s_RunDisp <= s_RunDisp;
            end else begin
                case (s_RunDisp)
                    RD_MINUS: begin
                        if ((s_ctrl_reg ^ s_dP6bit ^ s_dP4bit) != 1'b0) begin
                            s_RunDisp <= RD_PLUS;
                        end
                    end
                    RD_PLUS: begin
                        if ((s_ctrl_reg ^ s_dP6bit ^ s_dP4bit) != 1'b0) begin
                            s_RunDisp <= RD_MINUS;
                        end
                    end
                    default: s_RunDisp <= RD_MINUS;
                endcase
            end
        end
    end

    always_ff @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            s_in_8b_reg <= 8'b00000000;
        end else begin
            s_in_8b_reg <= encoder_in;
        end
    end

    always_ff @(posedge clk_in or posedge reset_in) begin
        if (reset_in) begin
            s_ctrl_reg <= 1'b0;
        end else begin
            s_ctrl_reg <= control_in;
        end
    end

endmodule