module tb_cdc_pulse_synchronizer;

    // Testbench signals
    logic src_clock;
    logic des_clock;
    logic rst_in;
    logic src_pulse;
    logic des_pulse;

    // Instantiate the DUT
    cdc_pulse_synchronizer uut (
        .src_clock(src_clock),
        .des_clock(des_clock),
        .rst_in(rst_in),
        .src_pulse(src_pulse),
        .des_pulse(des_pulse)
    );

    // Instantiate the stimulus generator
    stimulus_generator stim_gen (
        .src_clock(src_clock),
        .des_clock(des_clock),
        .rst_in(rst_in),
        .src_pulse(src_pulse)
    );

    // Main test sequence
    initial begin
        $dumpfile("test.vcd");
        $dumpvars(0, tb_cdc_pulse_synchronizer);
    end

endmodule

module stimulus_generator (
    output logic src_clock,
    output logic des_clock,
    output logic rst_in,
    output logic src_pulse
);

    // Clock periods (default values)
    int src_clock_period = 10; // 100 MHz
    int des_clock_period = 10; // 100 MHz

    // Clock generation
    initial begin
        src_clock = 1;
        forever #(src_clock_period / 2) src_clock = ~src_clock;
    end

    initial begin
        des_clock = 1;
        forever #(des_clock_period / 2) des_clock = ~des_clock;
    end

    // Common test logic
    task automatic run_test();
        rst_in <= 1;
        src_pulse <= 0;
        repeat (2) @(posedge src_clock);

        rst_in <= 0;
        @(posedge src_clock);
        src_pulse <= 1;
        @(posedge src_clock);
        src_pulse <= 0;
        @(posedge des_clock);
        @(posedge des_clock);
        @(posedge des_clock);
        @(posedge des_clock);
        @(posedge des_clock);
        @(posedge des_clock);
    endtask

    // Test Case 1: src_clock and des_clock same speed, same phase
    task automatic test_src_100MHz_des_100MHz_same_phase();
        src_clock_period = 10; // 100 MHz
        des_clock_period = 10; // 100 MHz
        $display("Test Case 1: src_clock = 100 MHz, des_clock = 100 MHz (same phase)");
        run_test();
    endtask

    // Test Case 2: src_clock fast, des_clock slow
    task automatic test_src_100MHz_des_50MHz();
        src_clock_period = 10; // 100 MHz
        des_clock_period = 20; // 50 MHz
        $display("Test Case 2: src_clock = 100 MHz, des_clock = 50 MHz");
        run_test();
    endtask

    // Test Case 3: src_clock slow, des_clock fast
    task automatic test_src_50MHz_des_100MHz();
        src_clock_period = 20; // 50 MHz
        des_clock_period = 10; // 100 MHz
        $display("Test Case 3: src_clock = 50 MHz, des_clock = 100 MHz");
        run_test();
    endtask

    // Test Case 4: src_clock and des_clock same speed, different phase
    task automatic test_src_100MHz_des_100MHz_different_phase();
        src_clock_period = 10; // 100 MHz
        des_clock_period = 10; // 100 MHz
        #5; // Introduce phase shift
        $display("Test Case 4: src_clock = 100 MHz, des_clock = 100 MHz (different phase)");
        run_test();
    endtask

    // Test Case 5: src_clock slow, des_clock fast
    task automatic test_src_100MHz_des_250MHz();
        src_clock_period = 10; // 100 MHz
        des_clock_period = 4;  // 250 MHz
        $display("Test Case 5: src_clock = 100 MHz, des_clock = 250 MHz");
        run_test();
    endtask

    // Test Case 6: Random clock frequencies and reset src_pulse
    task automatic test_random_clocks_and_reset();
        for (int i = 0; i < 10; i++) begin
            src_clock_period = $urandom_range(3, 20); // Random period between 3 and 20 ns
            des_clock_period = $urandom_range(3, 20); // Random period between 3 and 20 ns
            $display("Test Case 6 (Iteration %0d): src_clock = %0d MHz, des_clock = %0d MHz",
                     i, 1000 / src_clock_period, 1000 / des_clock_period);
            run_test();
        end
    endtask

    // Test Case 7: Reset Test
    task automatic test_reset();
        src_clock_period = 10; // 100 MHz
        des_clock_period = 10; // 100 MHz
        $display("Test Case 7: src_clock = 100 MHz, des_clock = 100 MHz (Reset Test)");
        run_test();
    endtask

    // Test Case 8: Close frequencies
    task automatic test_src_90MHz_des_100MHz();
        src_clock_period = 11; // ~90.9 MHz
        des_clock_period = 10; // 100 MHz
        $display("Test Case 8: src_clock = ~90.9 MHz, des_clock = 100 MHz");
        run_test();
    endtask

    // Test Case 9: Prime frequencies
    task automatic test_src_111p1MHz_des_83p33MHz();
        src_clock_period = 9;  // ~111.1 MHz
        des_clock_period = 12; // ~83.33 MHz
        $display("Test Case 9: src_clock = ~111.1 MHz, des_clock = ~83.33 MHz");
        run_test();
    endtask

    // Test Case 10: Distance frequencies
    task automatic test_src_1MHz_des_100MHz();
        src_clock_period = 1000; // 1 MHz
        des_clock_period = 10;   // 100 MHz
        $display("Test Case 10: src_clock = 1 MHz, des_clock = 100 MHz");
        run_test();
    endtask

    // Test Case 11: Inverse frequencies
    task automatic test_src_100MHz_des_1MHz();
        src_clock_period = 10;   // 100 MHz
        des_clock_period = 1000; // 1 MHz
        $display("Test Case 11: src_clock = 100 MHz, des_clock = 1 MHz");
        run_test();
    endtask

    // Main test sequence
    initial begin
        test_src_100MHz_des_100MHz_same_phase();
        test_src_100MHz_des_50MHz();
        test_src_50MHz_des_100MHz();
        test_src_100MHz_des_100MHz_different_phase();
        test_src_100MHz_des_250MHz();
        test_random_clocks_and_reset();
        test_reset();
        test_src_90MHz_des_100MHz();
        test_src_111p1MHz_des_83p33MHz();
        test_src_1MHz_des_100MHz();
        test_src_100MHz_des_1MHz();

        $display("All tests completed.");
        $finish;
    end

endmodule