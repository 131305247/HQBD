
`timescale 1ns / 1ps

module tb_lfsr_8bit;

  // Inputs
  reg        clock;
  reg        reset;
  reg  [7:0] lfsr_seed;
  reg        sel;  // Selector for NAND or NOR operation
  reg        dir;  // Direction control (0: LSB to MSB, 1: MSB to LSB)
  reg  [2:0] weight;  // Weight control signal

  // Outputs
  wire [7:0] lfsr_out;
  wire [7:0] lfsr_new;

  // Instantiate the LFSR DUT (Device Under Test)
  lfsr_8bit uut (
      .clock(clock),
      .reset(reset),
      .lfsr_seed(lfsr_seed),
      .sel(sel),
      .dir(dir),
      .weight(weight),
      .lfsr_new(lfsr_new)
  );

  // Clock generation: 100 MHz clock with 10ns period
  initial begin
    clock = 0;
    forever #5 clock = ~clock;
  end

  initial begin
    // Display LFSR output
    $monitor("Time=%0t | lfsr_new =%b | lfsr_seed=%b | sel=%b | dir=%b | weight=%b", $time,
             lfsr_new, lfsr_seed, sel, dir, weight);

    // Test case 1
    $display("=== Test: Reset Behavior ===");
    test_case(8'hAA, 0, 0, 3'b000);
    @(posedge clock);
    reset = 1;
    @(posedge clock);
    reset = 0;
    #10;
    // Test case 2
    test_case(8'hAA, 0, 0, 3'b001);
    @(posedge clock);
    reset = 1;
    @(posedge clock);
    reset = 0;
    #10;
    
    // Test case 3
    $display("=== Test: Toggle Direction ===");
    test_case(8'hAA, 0, 0, 3'b010);
    run_lfsr(5);
    test_case(8'hAA, 0, 1, 3'b010);
    run_lfsr(5);

    // Test case 4:
    $display("=== Test: Alternate Seed Values ===");
    test_case(8'h00, 0, 0, 3'b001);
    run_lfsr(5);
    test_case(8'hFF, 0, 0, 3'b101);
    run_lfsr(5);
    // Test case 5:
    $display("=== Test: Randomized Inputs ===");
    repeat (10) begin
      test_case($random, $random % 2, $random % 2, $random % 16);
      run_lfsr(5);
    end
    // Test case 6:
    $display("=== Test: all values ===");
    test_case(8'hAA, 0, 0, 3'b000);
    run_lfsr(5);
    test_case(8'hAA, 0, 0, 3'b001);
    run_lfsr(5);
    test_case(8'hAA, 0, 0, 3'b010);
    run_lfsr(5);
    test_case(8'hAA, 0, 0, 3'b011);
    run_lfsr(5);
    test_case(8'hAA, 0, 0, 3'b100);
    run_lfsr(5);
    test_case(8'hAA, 0, 0, 3'b101);
    run_lfsr(5);
    test_case(8'hAA, 0, 0, 3'b110);
    run_lfsr(5);
    test_case(8'hAA, 0, 0, 3'b111);
    run_lfsr(5);

    // Test case 7:
    test_case(8'hAA, 0, 1, 3'b000);
    run_lfsr(5);
    test_case(8'hAA, 0, 1, 3'b001);
    run_lfsr(5);
    test_case(8'hAA, 0, 1, 3'b010);
    run_lfsr(5);
    test_case(8'hAA, 0, 1, 3'b011);
    run_lfsr(5);
    test_case(8'hAA, 0, 1, 3'b100);
    run_lfsr(5);
    test_case(8'hAA, 0, 1, 3'b101);
    run_lfsr(5);
    test_case(8'hAA, 0, 1, 3'b110);
    run_lfsr(5);
    test_case(8'hAA, 0, 1, 3'b111);
    run_lfsr(5);

    // Test case 8:
    test_case(8'hAA, 1, 0, 3'b000);
    run_lfsr(5);
    test_case(8'hAA, 1, 0, 3'b001);
    run_lfsr(5);
    test_case(8'hAA, 1, 0, 3'b010);
    run_lfsr(5);
    test_case(8'hAA, 1, 0, 3'b011);
    run_lfsr(5);
    test_case(8'hAA, 1, 0, 3'b100);
    run_lfsr(5);
    test_case(8'hAA, 1, 0, 3'b101);
    run_lfsr(5);
    test_case(8'hAA, 1, 0, 3'b110);
    run_lfsr(5);
    test_case(8'hAA, 1, 0, 3'b111);
    run_lfsr(5);

    // Test case 9:
    test_case(8'hAA, 1, 1, 3'b000);
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b001);
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b010);
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b011);
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b100);
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b101);
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b110);
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b111);
    run_lfsr(5);

    // Test case 10:
    $display("=== Test: Reset in the Middle of Operation ===");
    test_case(8'hAA, 1, 0, 3'b011);
    run_lfsr(5);
    reset = 1;  
    @(posedge clock);
    reset = 0;
    run_lfsr(5);

    // Test case 11:
    $display("=== Test: Alternate Seed Values ===");
    test_case(8'h00, 0, 0, 3'b001); 
    run_lfsr(5);
    test_case(8'hFF, 0, 0, 3'b101);  
    run_lfsr(5);
    test_case(8'h55, 0, 1, 3'b110);  
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b011);  
    run_lfsr(5);

    // Test case 12:
    $display("=== Test: Randomized Weight Values ===");
    repeat (10) begin
      test_case(8'hA5, 0, 0, $random % 8);
      run_lfsr(5);
    end

    // Test case 13:
    $display("=== Test: Switching NAND and NOR ===");
    test_case(8'hCC, 0, 0, 3'b100);
    run_lfsr(5);
    test_case(8'hCC, 1, 0, 3'b100);
    run_lfsr(5);
    test_case(8'hCC, 0, 0, 3'b100);
    run_lfsr(5);

    // Test case 14:
    $display("=== Test: Minimum and Maximum Weight Values ===");
    test_case(8'hFF, 0, 0, 3'b000); 
    run_lfsr(5);
    test_case(8'hFF, 1, 1, 3'b111);  
    run_lfsr(5);

    // Test case 15:
    $display("=== Test: Rapid Direction Switching ===");
    test_case(8'hA5, 0, 0, 3'b010);
    run_lfsr(2);
    test_case(8'hA5, 0, 1, 3'b010);
    run_lfsr(2);
    test_case(8'hA5, 1, 0, 3'b010);
    run_lfsr(2);
    test_case(8'hA5, 1, 1, 3'b010);
    run_lfsr(2);

    // Test case 16:
    $display("=== Test: Transition Between Boundaries ===");
    test_case(8'hAA, 0, 0, 3'b000);
    run_lfsr(5);
    test_case(8'hAA, 0, 0, 3'b001);
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b111);
    run_lfsr(5);
    test_case(8'hAA, 1, 1, 3'b110);
    run_lfsr(5);

    // Test case 17:
    $display("=== Test: Switching NAND and NOR ===");
    test_case(8'hCC, 0, 0, 3'b100);
    run_lfsr(5);
    test_case(8'hCC, 1, 0, 3'b100);
    run_lfsr(5);
    test_case(8'hCC, 0, 0, 3'b100);
    run_lfsr(5);

    $finish;
  end

  // Task to set up a specific test case
  task test_case(input [7:0] seed, input sel_val, input dir_val, input [2:0] weight_val);
    begin
      reset = 1;
      lfsr_seed = seed;
      sel = sel_val;
      dir = dir_val;
      weight = weight_val;
      #10 reset = 0;

      if (!reset) begin
        // $display("Reset is low, output assigned to seed value: %h", lfsr_seed);
      end
      #10 reset = 1;
    end
  endtask

  task run_lfsr(input integer num_cycles);
    begin
      repeat (num_cycles) @(posedge clock);
    end
  endtask

endmodule