`timescale 1ns/1ps

module sorting_engine_stimulus_tb;

  //-------------------------------------------------------------------------
  // Parameter declarations
  //-------------------------------------------------------------------------
  parameter WIDTH = 8;
  localparam NUM_ELEMS = 8;

  //-------------------------------------------------------------------------
  // Signal declarations
  //-------------------------------------------------------------------------
  reg                     clk;
  reg                     rst;
  reg                     start;
  reg [NUM_ELEMS*WIDTH-1:0] in_data;
  wire                    done;
  wire [NUM_ELEMS*WIDTH-1:0] out_data;

  // Declare arrays for test stimulus.
  reg [WIDTH-1:0] arr1 [0:NUM_ELEMS-1];
  reg [WIDTH-1:0] arr2 [0:NUM_ELEMS-1];
  reg [WIDTH-1:0] arr3 [0:NUM_ELEMS-1];
  reg [WIDTH-1:0] arr4 [0:NUM_ELEMS-1];
  reg [WIDTH-1:0] arr5 [0:NUM_ELEMS-1];
  reg [WIDTH-1:0] arr6 [0:NUM_ELEMS-1];
  reg [WIDTH-1:0] arr7 [0:NUM_ELEMS-1];
  reg [WIDTH-1:0] arr_rand [0:NUM_ELEMS-1];
  integer i;
  integer j;

  //-------------------------------------------------------------------------
  // Instantiate the DUT
  //-------------------------------------------------------------------------
  sorting_engine #(.WIDTH(WIDTH)) dut (
    .clk(clk),
    .rst(rst),
    .start(start),
    .in_data(in_data),
    .done(done),
    .out_data(out_data)
  );

  //-------------------------------------------------------------------------
  // Clock generation: 10 ns period
  //-------------------------------------------------------------------------
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  //-------------------------------------------------------------------------
  // Task: Reset the DUT
  //-------------------------------------------------------------------------
  task reset_dut;
  begin
    rst = 0;
    @(posedge clk);
    rst     = 1;
    start   = 0;
    // Do not drive in_data here, so that stimulus is preserved.
    repeat(2) @(posedge clk);
    rst = 0;
    @(posedge clk);
  end
  endtask

  //-------------------------------------------------------------------------
  // Task: Apply Test Stimulus
  // This task applies a stimulus vector (packed as {A[7],...,A[0]})
  // and prints input/output values for visual verification.
  //-------------------------------------------------------------------------
  task apply_test(input [NUM_ELEMS*WIDTH-1:0] test_in, input string test_name);
  begin
    $display("---------------------------------------------------");
    $display("Starting Test: %s", test_name);
    
    // Drive the input vector after reset.
    in_data = test_in;
    start   = 0;
    
    // Issue a start pulse (one clock cycle).
    start = 1;
    @(posedge clk);
    start = 0;
    
    // Wait for the DUT to assert done.
    wait(done == 1);
    @(posedge clk);
    
    // Display input and output for the test.
    $display("Test: %-30s  Input:  0x%0h", test_name, test_in);
    $display("Test: %-30s  Output: 0x%0h", test_name, out_data);
    
    // Wait a couple of cycles before the next test.
    repeat(2) @(posedge clk);
  end
  endtask

  //-------------------------------------------------------------------------
  // Function: Pack 8 elements into a flat vector.
  // The elements are packed as {A[7], A[6], ..., A[0]}.
  //-------------------------------------------------------------------------
  function automatic [NUM_ELEMS*WIDTH-1:0] pack_vector8(
      input logic [WIDTH-1:0] a0,
      input logic [WIDTH-1:0] a1,
      input logic [WIDTH-1:0] a2,
      input logic [WIDTH-1:0] a3,
      input logic [WIDTH-1:0] a4,
      input logic [WIDTH-1:0] a5,
      input logic [WIDTH-1:0] a6,
      input logic [WIDTH-1:0] a7);
    pack_vector8 = {a7, a6, a5, a4, a3, a2, a1, a0};
  endfunction

  //-------------------------------------------------------------------------
  // Main stimulus generation block
  //-------------------------------------------------------------------------
  initial begin
    // Wait for global reset conditions.
    @(posedge clk);

    // Reset the DUT first.
    reset_dut;

    //-------------------------------------------------------------------------
    // Corner Case 1: Already Sorted
    // Internal array (from A[0] to A[7]): [1, 2, 3, 4, 5, 6, 7, 8]
    // Packed as: {8,7,6,5,4,3,2,1}
    //-------------------------------------------------------------------------
      arr1[0] = 1;  arr1[1] = 2;  arr1[2] = 3;  arr1[3] = 4;
      arr1[4] = 5;  arr1[5] = 6;  arr1[6] = 7;  arr1[7] = 8;
      apply_test(pack_vector8(arr1[0], arr1[1], arr1[2], arr1[3],
                              arr1[4], arr1[5], arr1[6], arr1[7]),
                "Already Sorted");

    //-------------------------------------------------------------------------
    // Corner Case 2: Reverse Sorted
    // Internal array: [8, 7, 6, 5, 4, 3, 2, 1]
    // Packed as: {1,2,3,4,5,6,7,8}
    //-------------------------------------------------------------------------
      arr2[0] = 8;  arr2[1] = 7;  arr2[2] = 6;  arr2[3] = 5;
      arr2[4] = 4;  arr2[5] = 3;  arr2[6] = 2;  arr2[7] = 1;
      apply_test(pack_vector8(arr2[0], arr2[1], arr2[2], arr2[3],
                              arr2[4], arr2[5], arr2[6], arr2[7]),
                "Reverse Sorted");

    //-------------------------------------------------------------------------
    // Corner Case 3: Random Unsorted Data
    // Example: [0x12, 0x34, 0x23, 0x45, 0x67, 0x56, 0x89, 0x78]
    //-------------------------------------------------------------------------
      arr3[0] = 8'h12;  arr3[1] = 8'h34;  arr3[2] = 8'h23;  arr3[3] = 8'h45;
      arr3[4] = 8'h67;  arr3[5] = 8'h56;  arr3[6] = 8'h89;  arr3[7] = 8'h78;
      apply_test(pack_vector8(arr3[0], arr3[1], arr3[2], arr3[3],
                              arr3[4], arr3[5], arr3[6], arr3[7]),
                "Random Unsorted");

    //-------------------------------------------------------------------------
    // Corner Case 4: All Elements Equal
    // All eight elements are 0x55.
    //-------------------------------------------------------------------------
      for (i = 0; i < NUM_ELEMS; i = i + 1)
        arr4[i] = 8'h55;
      apply_test(pack_vector8(arr4[0], arr4[1], arr4[2], arr4[3],
                              arr4[4], arr4[5], arr4[6], arr4[7]),
                "All Elements Equal");

    //-------------------------------------------------------------------------
    // Corner Case 5: Edge Values
    // Example values: [0x00, 0xFF, 0x10, 0xF0, 0x01, 0xFE, 0x02, 0xFD]
    //-------------------------------------------------------------------------
      arr5[0] = 8'h00;  arr5[1] = 8'hFF;  arr5[2] = 8'h10;  arr5[3] = 8'hF0;
      arr5[4] = 8'h01;  arr5[5] = 8'hFE;  arr5[6] = 8'h02;  arr5[7] = 8'hFD;
      apply_test(pack_vector8(arr5[0], arr5[1], arr5[2], arr5[3],
                              arr5[4], arr5[5], arr5[6], arr5[7]),
                "Edge Values");

    //-------------------------------------------------------------------------
    // Corner Case 6: Consecutive Operations
    // Test 6a: New unsorted vector
    // Example: [0x09, 0x03, 0x0F, 0x01, 0x0A, 0x02, 0x0B, 0x04]
    //-------------------------------------------------------------------------
      arr6[0] = 8'h09;  arr6[1] = 8'h03;  arr6[2] = 8'h0F;  arr6[3] = 8'h01;
      arr6[4] = 8'h0A;  arr6[5] = 8'h02;  arr6[6] = 8'h0B;  arr6[7] = 8'h04;
      apply_test(pack_vector8(arr6[0], arr6[1], arr6[2], arr6[3],
                              arr6[4], arr6[5], arr6[6], arr6[7]),
                "Consecutive Operation 1");

    // Test 6b: Follow-up with an already sorted vector
    // Example: [0x10, 0x20, 0x30, 0x40, 0x50, 0x60, 0x70, 0x80]
      arr7[0] = 8'h10;  arr7[1] = 8'h20;  arr7[2] = 8'h30;  arr7[3] = 8'h40;
      arr7[4] = 8'h50;  arr7[5] = 8'h60;  arr7[6] = 8'h70;  arr7[7] = 8'h80;
      apply_test(pack_vector8(arr7[0], arr7[1], arr7[2], arr7[3],
                              arr7[4], arr7[5], arr7[6], arr7[7]),
                "Consecutive Operation 2");

    //-------------------------------------------------------------------------
    // Stress Test: Random Stimulus Loop
    // Apply 100 random test vectors.
    //-------------------------------------------------------------------------
    for (j = 0; j < 100; j = j + 1) begin
      for (i = 0; i < NUM_ELEMS; i = i + 1)
        arr_rand[i] = $random; // generates a random value (fits WIDTH bits if WIDTH<=32)
      apply_test(pack_vector8(arr_rand[0], arr_rand[1], arr_rand[2], arr_rand[3],
                              arr_rand[4], arr_rand[5], arr_rand[6], arr_rand[7]),
                 $sformatf("Stress Test Iteration %0d", j+1));
    end

    $display("All stimulus generated.");
    $finish;
  end

endmodule