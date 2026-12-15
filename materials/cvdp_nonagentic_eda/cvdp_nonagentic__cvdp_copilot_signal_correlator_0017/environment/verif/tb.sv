module tb_signal_correlator();

    reg clk;
    reg reset;
    reg [7:0] input_signal;
    reg [7:0] reference_signal;
    wire [3:0] correlation_output;

    // Instantiate the Device Under Test (DUT)
    signal_correlator uut (
        .clk(clk),
        .reset(reset),
        .input_signal(input_signal),
        .reference_signal(reference_signal),
        .correlation_output(correlation_output)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // Generate a clock with a period of 10 ns
    end

    // Test stimulus and checkers
    initial begin
        // Initialize the VCD dump
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_signal_correlator);

        reset = 0;
        #10;

        // Reset and initialize
        reset = 1;
        input_signal = 0;
        reference_signal = 0;
        #10; 

        reset = 0;

        // Test Case 2: Two bits match
        input_signal = 8'b11110000;
        reference_signal = 8'b10101010;
        #10; 

        // Test Case 3: No bits match
        input_signal = 8'b00000000;
        reference_signal = 8'b11111111;
        #10; 


        // Test Case 4: Alternating bits match
        input_signal = 8'b01010101;
        reference_signal = 8'b10101010;
        #10;

        // Test Case 5: First four bits match
        input_signal = 8'b11110000;
        reference_signal = 8'b11111111;
        #10;

        // Test Case 6: Last four bits match
        input_signal = 8'b00001111;
        reference_signal = 8'b11111111;
        #10;

        // Test Case 7: Only one bit matches
        input_signal = 8'b10000000;
        reference_signal = 8'b10000001;
        #10;

        // Test Case 8: No bits match
        input_signal = 8'b00000000;
        reference_signal = 8'b00000000;
        #10;

        $finish; // End simulation
    end

endmodule