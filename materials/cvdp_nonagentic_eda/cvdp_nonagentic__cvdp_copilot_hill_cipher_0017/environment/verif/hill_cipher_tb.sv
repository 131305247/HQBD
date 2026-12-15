`timescale 1ns/1ps

module tb_hill_cipher;
  logic        clk;
  logic        reset;
  logic        start;
  logic [14:0] plaintext;
  logic [44:0] key;
  logic [14:0] ciphertext;
  logic        done;

  // Instantiate the DUT
  hill_cipher uut (
    .clk       (clk),
    .reset     (reset),
    .start     (start),
    .plaintext (plaintext),
    .key       (key),
    .ciphertext(ciphertext),
    .done      (done)
  );

  // Clock generation
  initial clk = 1'b0;
  always #5 clk = ~clk;

  // Apply stimuli
  initial begin
    $dumpfile("hill_cipher_tb.vcd");
    $dumpvars(0, tb_hill_cipher);

    // Initialize
    reset     = 1'b1;
    start     = 1'b0;
    plaintext = 15'd0;
    key       = 45'd0;

    repeat(3) @(posedge clk);
    reset = 1'b0;


    // Task usage
    do_test(15'h0000, 45'h0000000000); 
    do_test(15'h07e4, 45'h123456789A); 
    do_test(15'h3FFF, 45'h0AAAAAAAAB); 
    do_test(15'h1555, 45'h1FFF000123); 
    do_test(15'h2ABC, 45'h2ABCDE1111); 

    for (int i = 6; i <= 10; i++) begin
      do_test($random, $random);
    end

    do_test(15'h001F, 45'h0000001F1F); 
    do_test(15'h0BEE, 45'h00BEE12345); 
    do_test(15'h07EF, 45'hFEED0AB123); 
    do_test(15'h1234, 45'h0123456789); 
    do_test(15'h7FFF, 45'h3FFFFABCDF); 

    for (int i = 16; i <= 20; i++) begin
      do_test($random, $random);
    end

    do_test(15'h0F0F, 45'hF0F0F0F0F0); 
    do_test(15'h1B1B, 45'h1111122222); 
    do_test(15'h3C3C, 45'h3333344444); 
    do_test(15'h2F2F, 45'h55555AAAAB); 
    do_test(15'h5A5A, 45'h77777CCCCD); 

    for (int i = 26; i <= 30; i++) begin
      do_test($random, $random);
    end

    #50;
    $finish;
  end

  task do_test(input [14:0] p, input [44:0] k);
    begin
      @(posedge clk);
      start     = 1'b0;
      plaintext = p;
      key       = k;
      @(posedge clk);
      start = 1'b1; 
      @(posedge clk);
      start = 1'b0;
      wait (done == 1);
      @(posedge clk);
      $display(
        "[%0t] plaintext=%h, key=%h => ciphertext=%h, done=%b",
        $time, p, k, ciphertext, done
      );
    end
  endtask

endmodule