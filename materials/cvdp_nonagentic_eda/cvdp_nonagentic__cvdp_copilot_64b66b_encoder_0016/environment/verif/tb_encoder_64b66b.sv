`timescale 1ns/1ps

module tb_encoder_64b66b;

    // Testbench Signals
    logic clk_in;
    logic rst_in;
    logic stim_valid;
    logic [63:0] encoder_data_in;
    logic [7:0] encoder_control_in;
    logic [65:0] encoder_data_out;

    // Instantiate the DUT (Device Under Test)
    encoder_64b66b dut (
        .clk_in(clk_in),
        .rst_in(rst_in),
        .encoder_data_in(encoder_data_in),
        .encoder_control_in(encoder_control_in),
        .encoder_data_out(encoder_data_out)
    );

    // Instantiate the Stimulus Generator
    stimulus_generator stim_gen (
        .clk_in(clk_in),
        .rst_in(rst_in),
        .encoder_data_in(encoder_data_in),
        .encoder_control_in(encoder_control_in),
        .stim_valid(stim_valid)
    );

    // Clock Generation: 10ns period (100 MHz)
    initial begin
        clk_in = 1;
        forever #5 clk_in = ~clk_in;
    end

    // Data Dump Logic
    initial begin
        $dumpfile("test.vcd");
        $dumpvars(0);
    end

    logic [63:0] encoder_data_reg;
    logic [7:0] encoder_control_reg;
    logic stim_valid_reg;

    // Delay Reference Output by 1 Cycle
    always_ff @(posedge clk_in or posedge rst_in) begin
        if (rst_in) begin
            encoder_data_reg <= 64'b0;
            encoder_control_reg <= 8'b0;
            stim_valid_reg <= 8'b0;
        end else begin
            encoder_data_reg <= encoder_data_in;
            encoder_control_reg <= encoder_control_in;
            stim_valid_reg <= stim_valid;
        end
    end

    // Compare DUT output with Reference Logic
    always_ff @(negedge clk_in) begin
        if (stim_valid_reg) begin
            $display("Values at time %0t: DUT data input = %h, control_in = %h, DUT Output = %h", $time, encoder_data_in, encoder_control_in, encoder_data_out);
        end
    end

endmodule

module stimulus_generator (
    input logic clk_in,
    output logic rst_in,
    output logic [63:0] encoder_data_in,
    output logic [7:0] encoder_control_in,
    output logic stim_valid
);

    // Task to Apply a Reset
    task apply_reset;
        begin
            rst_in = 1;
            #10;
            rst_in = 0;
            #10;
        end
    endtask

    // Task to Apply a Test Vector
    task apply_test_vector(
        input logic [63:0] data,
        input logic [7:0] control
    );
        begin
            encoder_data_in = data;
            encoder_control_in = control;
            stim_valid = 1'b1;
            #10; // Wait for a clock cycle
        end
    endtask

    // Generate Stimulus
    initial begin
        $display("Starting Stimulus Generation...");

        // Initialize signals
        rst_in = 0;
        stim_valid = 1'b0;
        encoder_data_in = 64'b0;
        encoder_control_in = 8'b0;

        // Apply reset
        apply_reset;

        // Test Case 1: Data Encoding (All data octets)
        $display("Test Case 1: Data Encoding (All Data Octets)");
        apply_test_vector(64'hA5A5A5A5A5A5A5A5, 8'b00000000);

        // Test Case 2: Control Encoding (Control Characters)
        $display("Test Case 2: Control Encoding (Control Characters)");
        apply_test_vector(64'hFFFFFFFFFFFFFFFF, 8'b11111111);

        // Test Case 3: Edge Cases for Data Input
        $display("Test Case 3: Edge Cases for Data Input");
        apply_test_vector(64'h0000000000000000, 8'b00000000); // All zeros
        apply_test_vector(64'hFFFFFFFFFFFFFFFF, 8'b00000000); // All ones
        apply_test_vector(64'hAAAAAAAAAAAAAAAA, 8'b00000000); // Alternating A
        apply_test_vector(64'h5555555555555555, 8'b00000000); // Alternating 5

        // Test Case 4: Sync Word Transitions
        $display("Test Case 4: Sync Word Transitions");
        apply_test_vector(64'h123456789ABCDEF0, 8'b00000000); // Sync word = 2'b01
        apply_test_vector(64'h123456789ABCDEF0, 8'b11111111); // Sync word = 2'b10

        // Test Case 5: Exhaustive Control Input Test
        $display("Test Case 5: Exhaustive Control Input Test");
        for (int i = 0; i < 256; i++) begin
            encoder_control_in = i;
            encoder_data_in = $urandom; // Random data
            stim_valid = 1'b1;
            #10;
        end

        // Test Case 6: Randomized Test
        $display("Test Case 6: Randomized Test");
        for (int i = 0; i < 1000; i++) begin
            encoder_control_in = $urandom_range(0, 255); // Random 8-bit value
            encoder_data_in = {$urandom, $urandom};     // Random 64-bit value
            stim_valid = 1'b1;
            #10;
        end
        stim_valid = 1'b0;
        #10;

        // Test Case 7: Reset Scenarios
        $display("Test Case 7: Reset Scenarios");
        apply_test_vector(64'hDEADBEEFDEADBEEF, 8'b00000000); // Before reset
        stim_valid = 1'b0;
        #10;
        apply_reset; // Apply reset
        #10;
        apply_test_vector(64'hCAFEBABECAFEBABE, 8'b00000000); // Post-reset
        stim_valid = 1'b0;
        #10;

        // Finish the simulation
        $display("Test Complete.");
        $finish;
    end

endmodule