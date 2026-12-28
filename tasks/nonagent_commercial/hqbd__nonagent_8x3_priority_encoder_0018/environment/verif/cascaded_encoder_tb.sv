module cascaded_encoder_tb;

    // Parameters
    parameter N = 32;  // Total number of inputs (should be a power of 2)
    parameter M = 5;   // Output width (log2(N))

    // DUT Signals
    reg  [N-1:0] input_signal;  
    wire [M-1:0] out;
    wire [M-2:0] out_upper_half, out_lower_half;

    // Instantiate the Device Under Test (DUT)
    cascaded_encoder #(
        .N(N),
        .M(M)
    ) dut (
        .input_signal(input_signal),
        .out(out),
        .out_upper_half(out_upper_half),
        .out_lower_half(out_lower_half)
    );


    // Test sequence
    initial begin
        $display("Starting Testbench...");

        // Test case 1: No active bits (All 0s)
        input_signal = 0;
        
        #2; // Small delay 

        // Test case 2: Single bit set at different positions
        repeat (N) begin
            input_signal = 1 << $urandom_range(0, N-1);
            #2; // Small delay
        end

        #2; // Small delay

        // Test case 3: Multiple random bits set
        repeat (10) begin
            input_signal = $random;
            #2; // Small delay
        end

        #2; // Small delay
        // Test case 4: All bits set (should return highest index)
        input_signal = {N{1'b1}};

        $display("Testbench completed successfully!");
        $finish;
    end

endmodule