module tb_morse_encoder;

    reg [7:0] ascii_in;
    wire [5:0] morse_out;
    wire [3:0] morse_length;

    morse_encoder uut (
        .ascii_in(ascii_in),
        .morse_out(morse_out),
        .morse_length(morse_length)
    );

    initial begin
        $display("Running testbench for morse_encoder...");

        ascii_in = 8'h41; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h42; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h43; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h44; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h45; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h46; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h47; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h48; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h49; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h4A; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h4B; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h4C; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h4D; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h4E; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h4F; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h50; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h51; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h52; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h53; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h54; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h55; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h56; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h57; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h58; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h59; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h5A; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);

        ascii_in = 8'h30; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h31; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h32; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h33; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h34; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h35; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h36; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h37; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h38; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);
        ascii_in = 8'h39; #1;
        $display("Input: %c | Output: %b, %d", ascii_in, morse_out, morse_length);

        $finish;
    end

endmodule