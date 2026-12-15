module caesar_cipher_tb;
parameter PHRASE_WIDTH = 16;
localparam PHRASE_LEN = PHRASE_WIDTH / 8;
localparam KEY_WIDTH = PHRASE_LEN * 5;

reg [PHRASE_WIDTH-1:0] input_phrase;
reg [KEY_WIDTH-1:0] key_phrase;
reg decrypt;
wire [PHRASE_WIDTH-1:0] output_phrase;
integer i, test_count;

caesar_cipher #(
    .PHRASE_WIDTH(PHRASE_WIDTH),
    .PHRASE_LEN(PHRASE_LEN)
) uut (
    .input_phrase(input_phrase),
    .key_phrase(key_phrase),
    .decrypt(decrypt),
    .output_phrase(output_phrase)
);

task print_result(
    input integer tcount,
    input [PHRASE_WIDTH-1:0] in_phrase,
    input [PHRASE_WIDTH-1:0] out_phrase,
    input [KEY_WIDTH-1:0] keyph,
    input reg dec
);
    integer idx;
    reg [7:0] ch_in, ch_out;
    reg [8*PHRASE_LEN-1:0] disp_in;
    reg [8*PHRASE_LEN-1:0] disp_out;
    integer k_hi, k_lo;
begin
    disp_in  = {PHRASE_LEN*8{1'b0}};
    disp_out = {PHRASE_LEN*8{1'b0}};
    for (idx = 0; idx < PHRASE_LEN; idx = idx + 1) begin
        ch_in = in_phrase[idx*8 +: 8];
        ch_out = out_phrase[idx*8 +: 8];
        disp_in[idx*8 +: 8]  = (ch_in  >= 32 && ch_in  < 127) ? ch_in  : 8'h2E;
        disp_out[idx*8 +: 8] = (ch_out >= 32 && ch_out < 127) ? ch_out : 8'h2E;
    end
    k_hi = keyph[KEY_WIDTH-1:KEY_WIDTH-5];
    k_lo = keyph[KEY_WIDTH-6:0];
    $display("Test=%0d Time=%0t decrypt=%b input_phrase='%s' key_phrase=(%0d,%0d) output_phrase='%s'",
             tcount, $time, dec, disp_in, k_hi, k_lo, disp_out);
end
endtask

task do_test(
    input [PHRASE_WIDTH-1:0] t_input_phrase,
    input [KEY_WIDTH-1:0] t_key_phrase,
    input t_decrypt
);
begin
    input_phrase = t_input_phrase;
    key_phrase   = t_key_phrase;
    decrypt      = t_decrypt;
    #5;
    test_count = test_count + 1;
    print_result(test_count, input_phrase, output_phrase, key_phrase, decrypt);
end
endtask

initial begin
    test_count = 0;
    input_phrase = 0;
    key_phrase = 0;
    decrypt = 0;
    #10;

    do_test("AB", 10'h21, 0);
    do_test("AB", 10'h21, 1);
    do_test("AZ", 10'h45, 0);
    do_test("AZ", 10'h45, 1);
    do_test("az", 10'h23, 0);
    do_test("az", 10'h23, 1);
    do_test("zz", 10'h3ff, 0);
    do_test("zz", 10'h3ff, 1);
    do_test("HI", 10'ha5, 0);
    do_test("HI", 10'ha5, 1);
    do_test("Z?", 10'h86, 0);
    do_test("Z?", 10'h86, 1);
    do_test("z(", 10'h61, 0);
    do_test("z(", 10'h61, 1);
    do_test("Aa", 10'ha1, 0);
    do_test("Aa", 10'ha1, 1);
    do_test("09", 10'h42, 0);
    do_test("09", 10'h42, 1);
    do_test("!!", 10'h21, 0);
    do_test("!!", 10'h21, 1);

    for (i = 0; i < 20; i = i + 1) begin
        do_test({$random,$random} & {PHRASE_WIDTH{1'b1}}, {$random} & {KEY_WIDTH{1'b1}}, $random % 2);
    end

    do_test(16'h5a5a, 10'h15a, 0);
    do_test(16'h5a5a, 10'h15a, 1);
    do_test("ZZ", 10'h3e0, 0);
    do_test("ZZ", 10'h3e0, 1);
    do_test("zz", 10'h1f, 0);
    do_test("zz", 10'h1f, 1);
    do_test("{|", 10'h3ff, 0);
    do_test("{|", 10'h3ff, 1);
    do_test("`a", 10'h21, 0);
    do_test("`a", 10'h21, 1);
    do_test("zZ", 10'h34a, 0);
    do_test("zZ", 10'h34a, 1);
    do_test("ab", 10'h3f, 0);
    do_test("ab", 10'h3f, 1);
    do_test("Ay", 10'h1d, 0);
    do_test("Ay", 10'h1d, 1);
    do_test("Zz", 10'h3a2, 0);
    do_test("Zz", 10'h3a2, 1);
    do_test("XY", 10'ha6, 0);
    do_test("XY", 10'ha6, 1);
    do_test("xy", 10'h324, 0);
    do_test("xy", 10'h324, 1);

    #10;
    $finish;
end

endmodule