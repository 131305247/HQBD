module alu_seq (
    input             i_clk,       
    input             i_rst_b,    
    input      [3:0]  i_operand_a, 
    input      [3:0]  i_operand_b, 
    input      [2:0]  i_opcode,    
    input      [7:0]  i_key_in,    
    output reg [7:0]  o_result     
);
    `ifdef BUG_0
        localparam [7:0] p_key = 8'hBB;
    `else
        parameter [7:0] p_key = 8'hAA;
    `endif

    always @(posedge i_clk or negedge i_rst_b) begin
        if (!i_rst_b) begin
            `ifdef BUG_1
                o_result <= 8'h10;
            `else
                o_result <= 8'b0;
            `endif
        end 
        else begin
            `ifdef BUG_2
                if (i_key_in !== p_key) begin
                    case (i_opcode)
                        3'b000: 
                            o_result <= i_operand_a + i_operand_b;
                        3'b001: 
                            o_result <= i_operand_a - i_operand_b;
                        3'b010: 
                            o_result <= i_operand_a * i_operand_b;
                        3'b011: 
                            o_result <= {{4'b0},i_operand_a & i_operand_b};
                        3'b100: 
                            o_result <= {{4'b0},i_operand_a | i_operand_b};
                        3'b101: 
                            o_result <= {{4'b0},~i_operand_a};
                        3'b110: 
                            o_result <= {{4'b0},i_operand_a ^ i_operand_b};
                        3'b111: 
                            o_result <= {{4'b0},~(i_operand_a ^ i_operand_b)};
                    endcase
                end
                else begin
                    o_result <= 8'b0;
                end
            `elsif BUG_3
                if (i_key_in == p_key) begin
                    case (i_opcode)
                        3'b000: 
                            o_result <= i_operand_a - i_operand_b;
                        3'b001: 
                            o_result <= i_operand_a + i_operand_b;
                        3'b010: 
                            o_result <= i_operand_a * i_operand_b;
                        3'b011: 
                            o_result <= {{4'b0},i_operand_a & i_operand_b};
                        3'b100: 
                            o_result <= {{4'b0},i_operand_a ^ i_operand_b};
                        3'b101: 
                            o_result <= {{4'b0},~(i_operand_a^ i_operand_b)};
                        3'b110: 
                            o_result <= {{4'b0},i_operand_a | i_operand_b};
                        3'b111: 
                            o_result <= {{4'b0},~i_operand_a};
                    endcase
                end
                else begin
                    o_result <= 8'b0;
                end
            `elsif BUG_4
                if (i_key_in == p_key) begin
                    case (i_opcode)
                        3'b000: 
                            o_result <= i_operand_a + i_operand_b;
                        3'b001: 
                            o_result <= i_operand_a - i_operand_b;
                        3'b010: 
                            o_result <= i_operand_a * i_operand_b;
                        3'b011: 
                            o_result <= {{4'b0},i_operand_a & i_operand_b};
                        3'b100: 
                            o_result <= {{4'b0},i_operand_a | i_operand_b};
                        3'b101: 
                            o_result <= {{4'b0},~i_operand_a};
                        3'b110: 
                            o_result <= {{4'b0},i_operand_a ^ i_operand_b};
                        3'b111: 
                            o_result <= {{4'b0},~(i_operand_a ^ i_operand_b)};
                    endcase
                end
                else begin
                    o_result <= 8'h04;
                end    
            `else
                if (i_key_in == p_key) begin
                    case (i_opcode)
                        3'b000: 
                            o_result <= i_operand_a + i_operand_b;
                        3'b001: 
                            o_result <= i_operand_a - i_operand_b;
                        3'b010: 
                            o_result <= i_operand_a * i_operand_b;
                        3'b011: 
                            o_result <= {{4'b0},i_operand_a & i_operand_b};
                        3'b100: 
                            o_result <= {{4'b0},i_operand_a | i_operand_b};
                        3'b101: 
                            o_result <= {{4'b0},~i_operand_a};
                        3'b110: 
                            o_result <= {{4'b0},i_operand_a ^ i_operand_b};
                        3'b111: 
                            o_result <= {{4'b0},~(i_operand_a ^ i_operand_b)};
                    endcase
                end
                else begin
                    o_result <= 8'b0;
                end
            `endif
        end
    end

endmodule
