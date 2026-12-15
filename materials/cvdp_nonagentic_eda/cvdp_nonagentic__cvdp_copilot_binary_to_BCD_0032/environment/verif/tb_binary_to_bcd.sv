`timescale 1ns / 1ps

module tb_binary_to_bcd ();
  // Inputs
  logic [ 7:0] binary_in;
  // Outputs
  logic [11:0] bcd_out;
  // Instantiate the Binary to BCD Converter
  binary_to_bcd uut (
      .binary_in(binary_in),
      .bcd_out  (bcd_out)
  );

  // Task to display the results
  task display_result;
    input [7:0] binary;
    input [11:0] bcd;
    begin
      $display("Binary Input: %b (%0d) | BCD Output: %b (%0d)", binary, binary, bcd, {
               bcd[11:8], bcd[7:4], bcd[3:0]});
    end
  endtask

  initial begin
    $display("Starting Binary-to-BCD Testbench...");

    // Test case 1
    binary_in = 8'd0;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 2
    binary_in = 8'd1; 
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 3
    binary_in = 8'd5; 
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 4
    binary_in = 8'd7;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 5
    binary_in = 8'd9;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 6
    binary_in = 8'd10;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 7
    binary_in = 8'd20; 
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 8
    binary_in = 8'd22; 
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 9
    binary_in = 8'd33;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 10
    binary_in = 8'd44;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 11
    binary_in = 8'd49; 
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 12
    binary_in = 8'd50;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 13
    binary_in = 8'd55;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 14
    binary_in = 8'd77;  
    #10;
    display_result(binary_in, bcd_out);
  
    // Test case 15
    binary_in = 8'd99;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 16
    binary_in = 8'd100; 
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 17
    binary_in = 8'd123;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 18
    binary_in = 8'd128;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 19
    binary_in = 8'd150;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 20
    binary_in = 8'd166;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 21
    binary_in = 8'd177;
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 22
    binary_in = 8'd188;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 23
    binary_in = 8'd199; 
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 24
    binary_in = 8'd200;  
    #10;
    display_result(binary_in, bcd_out);    

    // Test case 25
    binary_in = 8'd211;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 26
    binary_in = 8'd219; 
    #10;
    display_result(binary_in, bcd_out);

    // Test case 27
    binary_in = 8'd222;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 28
    binary_in = 8'd225; 
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 29
    binary_in = 8'd237;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 30
    binary_in = 8'd247;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 31
    binary_in = 8'd250; 
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 32
    binary_in = 8'd255;  
    #10;
    display_result(binary_in, bcd_out);
    
    // Test case 33
    $display("Randomized Binary-to-BCD Testing...");
    for (int i = 0; i < 50; i++) begin
      binary_in = $urandom_range(0, 255);
      #10;
      display_result(binary_in, bcd_out);
    end

    // Test case 34
    $display("Full-Range Binary-to-BCD Testing...");
    for (int i = 0; i < 256; i = i + 1) begin
      binary_in = i;
      #10;
      display_result(binary_in, bcd_out);
    end

    $display("Binary-to-BCD Testbench Completed Successfully!");
    $finish;
  end
endmodule