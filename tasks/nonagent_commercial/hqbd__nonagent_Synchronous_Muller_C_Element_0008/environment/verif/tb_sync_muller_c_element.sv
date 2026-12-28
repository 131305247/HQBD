module tb_sync_muller_c_element ();

// Uncomment only one define at a time for specific test configurations
// `define TEST_2_INPUTS_PIPE_DEPTH_3
// `define TEST_3_INPUTS_PIPE_DEPTH_2
// `define TEST_4_INPUTS_PIPE_DEPTH_3
// `define TEST_2_INPUTS_PIPE_DEPTH_1

// -------------------------------------------------------------------------
// Parameter Declarations
// -------------------------------------------------------------------------
// NUM_INPUT   - Number of inputs
// PIPE_DEPTH  - Depth of the internal pipeline
// -------------------------------------------------------------------------
`ifdef TEST_2_INPUTS_PIPE_DEPTH_3
  parameter NUM_INPUT  = 2;
  parameter PIPE_DEPTH = 3;
`elsif TEST_3_INPUTS_PIPE_DEPTH_2
  parameter NUM_INPUT  = 3;
  parameter PIPE_DEPTH = 2;
`elsif TEST_4_INPUTS_PIPE_DEPTH_3
  parameter NUM_INPUT  = 4;
  parameter PIPE_DEPTH = 3;
`elsif TEST_2_INPUTS_PIPE_DEPTH_1
  parameter NUM_INPUT  = 2;
  parameter PIPE_DEPTH = 1;
`else
  parameter NUM_INPUT  = 5; // Default configuration
  parameter PIPE_DEPTH = 4;
`endif

parameter NUM_SAMPLES = 30;

// -------------------------------------------------------------------------
// Signal Declarations
// -------------------------------------------------------------------------
logic                  clk                  = 0; // Clock signal
logic                  srst                    ; // Reset signal (synchronous, active high)
logic                  clr                     ; // Clear signal
logic                  clk_en                  ; // Clock enable signal
logic [ NUM_INPUT-1:0] inp                     ; // Input signals
logic                  out                     ; // Output signal
logic                  start_test              ; // Signal to start input generation
logic [PIPE_DEPTH+2:0] start_test_reg          ; // Shift register for test control
logic                  constant_clk_en         ;
logic [          31:0] num_samples             ;
logic                  reset_num_samples       ;
logic                  constant_clr            ;
// -------------------------------------------------------------------------
// Module Instantiation
// -------------------------------------------------------------------------
sync_muller_c_element #(
  .NUM_INPUT(NUM_INPUT),
  .PIPE_DEPTH(PIPE_DEPTH)
) sync_muller_c_element_inst (
  .clk      (clk      ),
  .srst     (srst     ),
  .clr      (clr      ),
  .clk_en   (clk_en   ),
  .inp      (inp      ),
  .out      (out      )
);

// -------------------------------------------------------------------------
// Clock generation
// -------------------------------------------------------------------------
// Toggle clock every 1ns (Clock Period = 2ns)
always
    #1 clk = !clk;

// -------------------------------------------------------------------------
// Initial block to define testbench stimulus
// -------------------------------------------------------------------------
initial
begin
  // Initialize the signals
  srst = 1'b0;
  constant_clr = 1'b1;
  start_test = 0;
  constant_clk_en = 0;
  reset_num_samples = 0;
  #10;
  // Apply synchronous reset
  srst = 1'b1; // Assert reset
  repeat(20) @(posedge clk); // Hold reset for 20 clock cycles
  srst = 1'b0; // De-assert reset
  repeat(20) @(posedge clk); // Wait additional cycles after reset

  $display("Applying Stimulus . . . .");

  // Test Case 1: Drive inputs and verify output
  $display("INFO: Test Case 1: Input driving");
  constant_clr = 1'b1; // Configure clear
  constant_clk_en = 1'b1; // Configure clock enable
  repeat(2) @(posedge clk);
  start_test = 1'b1; // Start generating inputs
  repeat(NUM_SAMPLES) @(posedge clk);
  start_test = 1'b0; // Stop input generation
  repeat(PIPE_DEPTH+4) @(posedge clk); // Wait for pipeline to flush
  
  reset_num_samples = 1;

  // Apply synchronous reset
  srst = 1'b1; // Assert reset
  repeat(20) @(posedge clk); // Hold reset for 20 clock cycles
  srst = 1'b0; // De-assert reset
  repeat(20) @(posedge clk); // Wait additional cycles after reset

  // Test Case 2: Drive inputs and verify output with Clock enable toggle
  $display("INFO: Test Case 2: Input driving with clock enable toggle");
  constant_clr = 1'b1; // Configure clear
  constant_clk_en = 1'b0; // Configure clock enable
  repeat(2) @(posedge clk);
  reset_num_samples = 0;
  start_test = 1'b1; // Start generating inputs
  repeat(NUM_SAMPLES) @(posedge clk);
  start_test = 1'b0; // Stop input generation
  repeat(PIPE_DEPTH+4) @(posedge clk); // Wait for pipeline to flush
  
  reset_num_samples = 1;

  // Apply synchronous reset
  srst = 1'b1; // Assert reset
  repeat(20) @(posedge clk); // Hold reset for 20 clock cycles
  srst = 1'b0; // De-assert reset
  repeat(20) @(posedge clk); // Wait additional cycles after reset

  // Test Case 3: Drive inputs and verify output with Clear toggle
  $display("INFO: Test Case 3: Input driving with clear toggle");
  constant_clr = 1'b0; // Configure clear
  constant_clk_en = 1'b1; // Configure clock enable
  repeat(2) @(posedge clk);
  reset_num_samples = 0;
  start_test = 1'b1; // Start generating inputs
  repeat(NUM_SAMPLES) @(posedge clk);
  start_test = 1'b0; // Stop input generation
  repeat(PIPE_DEPTH+4) @(posedge clk); // Wait for pipeline to flush
  
  $display("INFO: Stimulus has been applied!");

  // Wait for one more clock cycle before terminating the simulation
  @(posedge clk);
  $finish;
end

// -------------------------------------------------------------------------
// Input generation and queues
// -------------------------------------------------------------------------

always_ff @(posedge clk)
  if (srst)
    num_samples <= '0;
  else if (reset_num_samples)
    num_samples <= '0;
  else if (start_test_reg[0])
    num_samples <= num_samples + 1;

always_ff @(posedge clk)
  if (srst)
    start_test_reg <= '0;
  else
    start_test_reg <= {start_test_reg[PIPE_DEPTH+1:0],start_test};

always_ff @(posedge clk)
  if (srst)
    inp <= '0; // Reset input
  else if (start_test_reg[0] && num_samples > 19)
    inp <= ($urandom_range(0,1) == 0) ? '0 : (1 << NUM_INPUT)-1; // Generate all 1's or all 0's
  else if (start_test_reg[0])
    inp <= weighted_random(); // Generate random inputs
  else
    inp <= '0;

always_ff @(posedge clk)
  if (srst)
    clk_en <= 1'b0;
  else if (start_test_reg[0] && constant_clk_en)
    clk_en <= 1'b1 ;
  else if (start_test_reg[0] && num_samples <= 9)
    clk_en <= 1'b1 ;
  else if (start_test_reg[0] && num_samples > 9 && num_samples <= 19)
    clk_en <= 1'b0 ;
  else if (start_test_reg[0] && num_samples > 19)
    clk_en <= 1'b1 ;

always_ff @(posedge clk)
  if (srst)
    clr <= 1'b0;
  else if (start_test_reg[0] && constant_clr)
    clr <= 1'b0 ;
  else if (start_test_reg[0] && num_samples > 19)
    clr <= 1'b1 ;
  else
    clr <= 1'b0;

// Function to generate weighted random inputs
function logic [NUM_INPUT-1:0] weighted_random();
    int rand_val;
    rand_val = $urandom_range(1, 10); // Generate random number in range [1, 10]
    if (rand_val < 7)
        return ($urandom_range(0,1) == 0) ? '0 : (1 << NUM_INPUT)-1; // 60% chance for all 1's or all 0's
    else
        return $urandom_range(0, (1 << NUM_INPUT)-1); // 40% chance for random pattern
endfunction

endmodule