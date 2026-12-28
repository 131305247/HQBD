module tb_moving_average ();

// -------------------------------------------------------------------------
// Parameter Declarations
// -------------------------------------------------------------------------
parameter NUM_INPUTS = 100; // Number of test inputs
parameter MIN_VALUE = 'd0;  // Minimum input value
parameter MAX_VALUE = 'd2000; // Maximum input value


// -------------------------------------------------------------------------
// Signal Declarations
// -------------------------------------------------------------------------
logic                  clk = 0;      // Clock signal
logic                  reset;        // Active-high reset signal
logic                  enable;       // Enable signal
logic [11:0]           data_in;      // 12-bit input data
logic [11:0]           data_out;     // 12-bit output data
logic                  start_test = 0; // Start test signal
logic                  start_test_reg; // Register to store start_test signal

// -------------------------------------------------------------------------
// Module Instantiation
// -------------------------------------------------------------------------

// Instantiate the moving_average module
moving_average moving_average_inst (
    .clk        (clk     ),
    .reset      (reset   ),
    .enable     (enable  ),
    .data_in    (data_in ),
    .data_out   (data_out)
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
    // Apply synchronous reset
    reset = 1'b1; // Assert reset
    repeat(20) @(posedge clk); // Hold reset for 20 clock cycles
    reset = 1'b0; // De-assert reset
    repeat(20) @(posedge clk); // Wait additional cycles after reset

    $display ("Applying stimulus . . .");
    repeat(2) @(posedge clk);
    start_test = 1'b1; // Start generating input values
    repeat(NUM_INPUTS) @(posedge clk); // Generate NUM_INPUTS test values
    start_test = 1'b0; // Stop input generation

    repeat(2) @(posedge clk);
    $display ("Stimulus has been applied");
    // End simulation
    $finish;
end

// -------------------------------------------------------------------------
// Start test register logic
// -------------------------------------------------------------------------
// Latch the start_test signal into start_test_reg
always_ff @(posedge clk)
    if (reset)
        start_test_reg <= 1'b0;
    else  
        start_test_reg <= start_test;

// -------------------------------------------------------------------------
// Input Data Generation
// -------------------------------------------------------------------------
// Generate random input data when start_test_reg is high
always_ff @(posedge clk)
    if (reset)
        data_in <= '0; // Reset input data
    else if (start_test_reg)
        data_in <= $urandom_range(MIN_VALUE, MAX_VALUE); // Generate random data
    else
        data_in <= '0; // Set data_in to zero when test is not active

// -------------------------------------------------------------------------
// Enable Signal Generation
// -------------------------------------------------------------------------
// Enable signal follows start_test_reg
always_ff @(posedge clk)
    if (reset)
        enable <= '0; // Reset enable signal
    else if (start_test_reg)
        enable <= 1'b1; // Enable processing when start_test_reg is high

endmodule