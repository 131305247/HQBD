module tb_bcd_adder();
    
    // Inputs
    reg [3:0] a;
    reg [3:0] b;

    // Outputs
    wire [3:0] sum;
    wire cout;

    // Instantiate the BCD adder
    bcd_adder uut (
        .a(a),
        .b(b),
        .sum(sum),
        .cout(cout)
    );

    // Task to validate the BCD addition
    task run_bcd_addition(
        input [3:0] in_a,
        input [3:0] in_b
    );
    begin
        a = in_a;
        b = in_b;
        #10;
        // Display test case information
        $display(" A: %d | B: %d | Sum: %d | Cout: %b", a, b, sum, cout);
    end
    endtask

    // Task to run all test cases
    task run_tests;
    begin
        $display("Starting BCD Adder Tests...");
        
        for (integer i = 0; i < 10; i = i + 1) begin
            for (integer j = 0; j < 10; j = j + 1) begin
                run_bcd_addition(i, j);
            end
        end
    end
    endtask

    // Initial block to run tests
    initial begin
        run_tests();
        #50;
        $finish;
    end

    // Generate VCD waveform file
    initial begin
        $dumpfile("bcd_adder.vcd");
        $dumpvars(0, tb_bcd_adder);
    end

endmodule