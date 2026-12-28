module testbench_for_tx;

  reg [3:0] data_in;         // Input for the transmitter
  wire [7:0] data_out;       // Output from the transmitter
  
  parameter TEST_CASE = 20;

  // Instantiate the transmitter module
  hamming_code_tx_for_4bit uut_transmitter (
    .data_in(data_in),
    .data_out(data_out)
  );
  
integer i;
  initial 
  begin
    $dumpfile("dump.vcd");
    $dumpvars(1);
    
    // Generate and test multiple sets of corner case data
    $display("-------corner case-------------------");

    for (i = 0; i < 2**4; i = i + 1) begin
    
      // Generate random 4-bit data
      data_in = i;  // Generates a random number between 0 and 15

      // Display the original data
      $display("FROM TESTBENCH: Original 4-bit data: %b", data_in);

      // Wait for the transmitter to process the data
      #10;

      // Print the transmitted 8-bit data
      $display("FROM DESIGN: Transmitted 8-bit data: %b", data_out);
  
    end
    
    $display("-------------random case----------------------");
    // Generate and test multiple sets of random case data
    for (i = 0; i < TEST_CASE; i = i + 1) begin
    
      // Generate random 4-bit data
      data_in = $random;  // Generates a random number between 0 and 15

      // Display the original data
      $display("FROM TESTBENCH: Original 4-bit data: %b", data_in);

      // Wait for the transmitter to process the data
      #10;

      // Print the transmitted 8-bit data
      $display("FROM DESIGN: Transmitted 8-bit data: %b", data_out);
  
    end
    $display("-----------------------------------");

    $finish; // End the simulation
  end

endmodule
