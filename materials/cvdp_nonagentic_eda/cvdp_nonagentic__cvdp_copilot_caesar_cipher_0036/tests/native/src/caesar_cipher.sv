`timescale 1ns/1ps

module caesar_cipher #(
    parameter PHRASE_WIDTH = 8,
    parameter PHRASE_LEN   = PHRASE_WIDTH / 8
)(
    input  wire [PHRASE_WIDTH-1:0]       input_phrase,
    input  wire [(PHRASE_LEN * 5) - 1:0] key_phrase,
    input  wire                          decrypt,
    output reg  [PHRASE_WIDTH-1:0]       output_phrase
);
    integer i;
    reg [7:0] current_char;
    reg [4:0] current_key;

    always @(*) begin
        output_phrase = {PHRASE_WIDTH{1'b0}};
        if (PHRASE_LEN > 0) begin
            for (i = 0; i < PHRASE_LEN; i = i + 1) begin
                current_char = input_phrase[i*8 +: 8];
                current_key  = key_phrase[i*5 +: 5];
                if (decrypt) begin
                    if (current_char >= "A" && current_char <= "Z") begin
                        `ifndef BUG_0
                            output_phrase[i*8 +: 8] = ((current_char - "A" - current_key + 26) % 26) + "A";
                        `else
                            output_phrase[i*8 +: 8] = ((current_char - "A" + current_key + 26) % 26) + "A";
                        `endif
                    end
                    else if (current_char >= "a" && current_char <= "z")
                        output_phrase[i*8 +: 8] = ((current_char - "a" - current_key + 26) % 26) + "a";
                    else begin
                        `ifndef BUG_2
                            output_phrase[i*8 +: 8] = current_char - current_key;
                        `else
                            output_phrase[i*8 +: 8] = current_char + current_key;
                        `endif
                    end
                end
                else begin
                    if (current_char >= "A" && current_char <= "Z") begin
                        `ifndef BUG_1
                            output_phrase[i*8 +: 8] = ((current_char - "A" + current_key) % 26) + "A";
                        `else
                            output_phrase[i*8 +: 8] = ((current_char - "A" - current_key) % 26) + "A";
                        `endif
                    end
                    else if (current_char >= "a" && current_char <= "z")
                        output_phrase[i*8 +: 8] = ((current_char - "a" + current_key) % 26) + "a";
                    else begin
                        `ifndef BUG_3
                            output_phrase[i*8 +: 8] = current_char + current_key;
                        `else
                            output_phrase[i*8 +: 8] = current_char - current_key;
                        `endif
                    end
                end
            end
        end
    end
endmodule