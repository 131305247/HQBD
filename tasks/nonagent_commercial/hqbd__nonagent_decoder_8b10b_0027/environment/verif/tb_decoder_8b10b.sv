
module tb_decoder_8b10b;

    logic clk_in;
    logic reset_in;
    logic [9:0] decoder_in;
    logic [7:0] decoder_out;
    logic control_in;
    logic control_out;
    logic decoder_valid_in;
    logic decoder_valid_out;
    logic [9:0] control_symbols [0:23];

    initial begin
        clk_in = 1;
        forever #5 clk_in = ~clk_in; // 100 MHz clock
    end

    decoder_8b10b uut (
        .clk_in(clk_in),
        .reset_in(reset_in),
        .control_in(control_in),
        .decoder_in(decoder_in),
        .decoder_valid_in(decoder_valid_in),
        .decoder_out(decoder_out),
        .decoder_valid_out(decoder_valid_out),
        .control_out(control_out)
    );

    initial begin
        $dumpfile("tb_decoder_8b10b.vcd");
        $dumpvars(0, tb_decoder_8b10b);

        test_reset_behavior();
        test_continuous_control_symbol();
        test_random_control_symbol();
        test_same_control_symbol();
        test_random_invalid_control_input();
        test_random_imbalanced_control_symbol();
        test_seq_data_symbol();
        test_random_data_symbol();
        test_incremental_data_symbol();

        #1000;
        $display("All tests completed successfully");
        $finish;
    end

    always @(negedge clk_in) begin
        if (decoder_valid_out) begin 
            $display("Stimulus sent: Decoder Input = %b, Decoder control Input = %b, Decoder valid Input = %b",
                     decoder_in, control_in, decoder_valid_in);
        end
    end

    int i;

    initial begin
        decoder_valid_in = 0;
        control_in = 0;
        reset_in = 1;
        @(posedge clk_in);
        @(posedge clk_in);
        reset_in = 0;
        $display("DUT Initialized");

        control_symbols[0]  = 10'b0011110100; // K28d0_RD0
        control_symbols[1]  = 10'b1100001011; // K28d0_RD1
        control_symbols[2]  = 10'b0011111001; // K28d1_RD0
        control_symbols[3]  = 10'b1100000110; // K28d1_RD1
        control_symbols[4]  = 10'b0011110101; // K28d2_RD0
        control_symbols[5]  = 10'b1100001010; // K28d2_RD1
        control_symbols[6]  = 10'b0011110011; // K28d3_RD0
        control_symbols[7]  = 10'b1100001100; // K28d3_RD1
        control_symbols[8]  = 10'b0011110010; // K28d4_RD0
        control_symbols[9]  = 10'b1100001101; // K28d4_RD1
        control_symbols[10] = 10'b0011111010; // K28d5_RD0
        control_symbols[11] = 10'b1100000101; // K28d5_RD1
        control_symbols[12] = 10'b0011110110; // K28d6_RD0
        control_symbols[13] = 10'b1100001001; // K28d6_RD1
        control_symbols[14] = 10'b0011111000; // K28d7_RD0
        control_symbols[15] = 10'b1100000111; // K28d7_RD1
        control_symbols[16] = 10'b1110101000; // K23d7_RD0
        control_symbols[17] = 10'b0001010111; // K23d7_RD1
        control_symbols[18] = 10'b1101101000; // K27d7_RD0
        control_symbols[19] = 10'b0010010111; // K27d7_RD1
        control_symbols[20] = 10'b1011101000; // K29d7_RD0
        control_symbols[21] = 10'b0100010111; // K29d7_RD1
        control_symbols[22] = 10'b0111101000; // K30d7_RD0
        control_symbols[23] = 10'b1000010111; // K30d7_RD1
    end

    task test_reset_behavior();
        begin
            $display("Running Test: Reset Behavior");
            decoder_in <= 10'b0;
            decoder_valid_in <= 0;
            @(posedge clk_in);
            reset_in <= 1;
            @(posedge clk_in);
            reset_in <= 0;
            @(posedge clk_in);
        end
    endtask

    task test_continuous_control_symbol();
        begin
            $display("Running Test: Continuous Control Symbols");
            decoder_valid_in <= 0;
            decoder_in <= 10'b0;
            reset_in <= 1;
            control_in <= 0;
            @(posedge clk_in);
            @(posedge clk_in);
            for (i = 0; i < 24; i++) begin
                @(posedge clk_in);
                decoder_in <= control_symbols[i];
                reset_in <= 0;
                control_in <= 1;
                decoder_valid_in <= 1;
            end
        end
    endtask

    task test_random_control_symbol();
        begin
            $display("Running Test: Random Control Symbols");
            decoder_valid_in <= 0;
            decoder_in <= 10'b0;
            reset_in <= 1;
            control_in <= 0;
            @(posedge clk_in);
            @(posedge clk_in);

            for (i = 0; i < 10; i++) begin
                @(posedge clk_in);
                decoder_in <= control_symbols[$urandom_range(0, 23)];
                reset_in <= 0;
                control_in <= 1;
                decoder_valid_in <= 1;
            end
        end
    endtask

    task test_same_control_symbol();
        begin
            $display("Running Test: Same Control Symbol");
            decoder_valid_in <= 0;
            decoder_in <= 10'b0;
            reset_in <= 1;
            control_in <= 0;
            @(posedge clk_in);
            @(posedge clk_in);
            for (i = 0; i < 20; i++) begin
                @(posedge clk_in);
                decoder_in <= 10'b0011110110;
                reset_in <= 0;
                control_in <= 1;
                decoder_valid_in <= 1;
            end
        end
    endtask

    task test_random_invalid_control_input();
        logic [9:0] invalid_control_symbols [0:9];
        begin
            $display("Running Test: Random Invalid Control Inputs");

            
            invalid_control_symbols[0] = 10'b1111111111;
            invalid_control_symbols[1] = 10'b0000000000;
            invalid_control_symbols[2] = 10'b1010101010;
            invalid_control_symbols[3] = 10'b0101010101;
            invalid_control_symbols[4] = 10'b1110001110;
            invalid_control_symbols[5] = 10'b1101101101;
            invalid_control_symbols[6] = 10'b0010010010;
            invalid_control_symbols[7] = 10'b1000000001;
            invalid_control_symbols[8] = 10'b0111100000;
            invalid_control_symbols[9] = 10'b1100011110;

            
            decoder_valid_in <= 0;
            decoder_in <= 10'b0;
            reset_in <= 1;
            control_in <= 0;
            @(posedge clk_in);
            @(posedge clk_in);
            reset_in <= 0;

            
            for (i = 0; i < 10; i++) begin
                @(posedge clk_in);
                control_in <= 1;
                decoder_valid_in <= 1;
                decoder_in <= invalid_control_symbols[i]; 
            end

            
            @(posedge clk_in);
            decoder_valid_in <= 0;
            control_in <= 0;
            decoder_in <= 10'b0;
        end
    endtask

    task test_random_imbalanced_control_symbol();
        logic [9:0] imbalanced_control_symbols [0:9];
        begin
            $display("Running Test: Random Imbalanced Control Symbols");

            
            imbalanced_control_symbols[0] = 10'b0011111001; 
            imbalanced_control_symbols[1] = 10'b1100000110; 
            imbalanced_control_symbols[2] = 10'b0011110101; 
            imbalanced_control_symbols[3] = 10'b1100001010; 
            imbalanced_control_symbols[4] = 10'b0011110011; 
            imbalanced_control_symbols[5] = 10'b1100001100; 
            imbalanced_control_symbols[6] = 10'b0011111010; 
            imbalanced_control_symbols[7] = 10'b1100000101; 
            imbalanced_control_symbols[8] = 10'b0011110110; 
            imbalanced_control_symbols[9] = 10'b1100001001; 

            decoder_valid_in <= 0;
            decoder_in <= 10'b0;
            reset_in <= 1;
            control_in <= 0;
            @(posedge clk_in);
            @(posedge clk_in);
            reset_in <= 0;

            for (i = 0; i < 10; i++) begin
                @(posedge clk_in);
                decoder_in <= imbalanced_control_symbols[$urandom_range(0, 9)];
                control_in <= 1;
                decoder_valid_in <= 1;
            end

            @(posedge clk_in);
            decoder_valid_in <= 0;
            control_in <= 0;
            decoder_in <= 10'b0;
        end
    endtask

    task test_seq_data_symbol();
        logic [9:0] imbalanced_control_symbols [0:9]; 
        begin
            $display("Running Test: Random 10 data Symbols");

            imbalanced_control_symbols[0] = 10'b1001110100; 
            imbalanced_control_symbols[1] = 10'b1000101011; 
            imbalanced_control_symbols[2] = 10'b0110011011; 
            imbalanced_control_symbols[3] = 10'b1010010011; 
            imbalanced_control_symbols[4] = 10'b1000110101; 
            imbalanced_control_symbols[5] = 10'b0011101110; 
            imbalanced_control_symbols[6] = 10'b0100011110; 
            imbalanced_control_symbols[7] = 10'b1011100001; 
            imbalanced_control_symbols[8] = 10'b0111100001; 
            imbalanced_control_symbols[9] = 10'b0100011110; 

            decoder_valid_in <= 0;
            decoder_in <= 10'b0;
            reset_in <= 1;
            control_in <= 0;
            @(posedge clk_in);
            @(posedge clk_in);
            reset_in <= 0;

            for (i = 0; i < 10; i++) begin
                @(posedge clk_in);
                decoder_in <= imbalanced_control_symbols[$urandom_range(0, 9)];
                control_in <= 0;
                decoder_valid_in <= 1;
            end

            @(posedge clk_in);
            decoder_valid_in <= 0;
            control_in <= 0;
            decoder_in <= 10'b0;
        end
    endtask

    task test_random_data_symbol();
        logic [9:0] allowed_values [0:511] = '{
            10'b1001110100, 10'b0110001011, 10'b0111010010, 10'b1000101101, 10'b1011010101, 10'b0100100101, 10'b1100010110, 10'b1100010110,
            10'b0111010100, 10'b1000101011, 10'b1011010010, 10'b0100101101, 10'b1100010101, 10'b1100010101, 10'b1101010110, 10'b0010100110,
            10'b1011010100, 10'b0100101011, 10'b1100011101, 10'b1100010010, 10'b1101010101, 10'b0010100101, 10'b1010010110, 10'b1010010110,
            10'b1100011011, 10'b1100010100, 10'b1101010010, 10'b0010101101, 10'b1010010101, 10'b1010010101, 10'b0110010110, 10'b0110010110,
            10'b1101010100, 10'b0010101011, 10'b1010011101, 10'b1010010010, 10'b0110010101, 10'b0110010101, 10'b1110000110, 10'b0001110110,
            10'b1010011011, 10'b1010010100, 10'b0110011101, 10'b0110010010, 10'b1110000101, 10'b0001110101, 10'b1110010110, 10'b0001100110,
            10'b0110011011, 10'b0110010100, 10'b1110001101, 10'b0001110010, 10'b1110010101, 10'b0001100101, 10'b1001010110, 10'b1001010110,
            10'b1110001011, 10'b0001110100, 10'b1110010010, 10'b0001101101, 10'b1001010101, 10'b1001010101, 10'b0101010110, 10'b0101010110,
            10'b1110010100, 10'b0001101011, 10'b1001011101, 10'b1001010010, 10'b0101010101, 10'b0101010101, 10'b1101000110, 10'b1101000110,
            10'b1001011011, 10'b1001010100, 10'b0101011101, 10'b0101010010, 10'b1101000101, 10'b1101000101, 10'b0011010110, 10'b0011010110,
            10'b0101011011, 10'b0101010100, 10'b1101001101, 10'b1101000010, 10'b0011010101, 10'b0011010101, 10'b1011000110, 10'b1011000110,
            10'b1101001011, 10'b1101000100, 10'b0011011101, 10'b0011010010, 10'b1011000101, 10'b1011000101, 10'b0111000110, 10'b0111000110,
            10'b0011011011, 10'b0011010100, 10'b1011001101, 10'b1011000010, 10'b0111000101, 10'b0111000101, 10'b0101110110, 10'b1010000110,
            10'b1011001011, 10'b1011000100, 10'b0111001101, 10'b0111000010, 10'b0101110101, 10'b1010000101, 10'b0110110110, 10'b1001000110,
            10'b0111001011, 10'b0111000100, 10'b0101110010, 10'b1010001101, 10'b0110110101, 10'b1001000101, 10'b1000110110, 10'b1000110110,
            10'b0101110100, 10'b1010001011, 10'b0110110010, 10'b1001001101, 10'b1000110101, 10'b1000110101, 10'b0100110110, 10'b0100110110,
            10'b0110110100, 10'b1001001011, 10'b1000111101, 10'b1000110010, 10'b0100110101, 10'b0100110101, 10'b1100100110, 10'b1100100110,
            10'b1000111011, 10'b1000110100, 10'b0100111101, 10'b0100110010, 10'b1100100101, 10'b1100100101, 10'b0010110110, 10'b0010110110,
            10'b0100111011, 10'b0100110100, 10'b1100101101, 10'b1100100010, 10'b0010110101, 10'b0010110101, 10'b1010100110, 10'b1010100110,
            10'b1100101011, 10'b1100100100, 10'b0010111101, 10'b0010110010, 10'b1010100101, 10'b1010100101, 10'b0110100110, 10'b0110100110,
            10'b0010111011, 10'b0010110100, 10'b1010101101, 10'b1010100010, 10'b0110100101, 10'b0110100101, 10'b1110100110, 10'b0001010110,
            10'b1010101011, 10'b1010100100, 10'b0110101101, 10'b0110100010, 10'b1110100101, 10'b0001010101, 10'b1100110110, 10'b0011000110,
            10'b0110101011, 10'b0110100100, 10'b1110100010, 10'b0001011101, 10'b1100110101, 10'b0011000101, 10'b1001100110, 10'b1001100110,
            10'b1110100100, 10'b0001011011, 10'b1100110010, 10'b0011001101, 10'b1001100101, 10'b1001100101, 10'b0101100110, 10'b0101100110,
            10'b1100110100, 10'b0011001011, 10'b1001101101, 10'b1001100010, 10'b0101100101, 10'b0101100101, 10'b1101100110, 10'b0010010110,
            10'b1001101011, 10'b1001100100, 10'b0101101101, 10'b0101100010, 10'b1101100101, 10'b0010010101, 10'b0011100110, 10'b0011100110,
            10'b0101101011, 10'b0101100100, 10'b1101100010, 10'b0010011101, 10'b0011100101, 10'b0011100101, 10'b1011100110, 10'b0100010110,
            10'b1101100100, 10'b0010011011, 10'b0011101101, 10'b0011100010, 10'b1011100101, 10'b0100010101, 10'b0111100110, 10'b1000010110,
            10'b0011101011, 10'b0011100100, 10'b1011100010, 10'b0100011101, 10'b0111100101, 10'b1000010101, 10'b1010110110, 10'b0101000110,
            10'b1011100100, 10'b0100011011, 10'b0111100010, 10'b1000011101, 10'b1010110101, 10'b0101000101, 10'b1001110001, 10'b0110001110,
            10'b0111100100, 10'b1000011011, 10'b1010110010, 10'b0101001101, 10'b1001110011, 10'b0110001100, 10'b0111010001, 10'b1000101110,
            10'b1010110100, 10'b0101001011, 10'b1001111010, 10'b0110001010, 10'b0111010011, 10'b1000101100, 10'b1011010001, 10'b0100101110,
            10'b1001111001, 10'b0110001001, 10'b0111011010, 10'b1000101010, 10'b1011010011, 10'b0100101100, 10'b1100011110, 10'b1100010001,
            10'b0111011001, 10'b1000101001, 10'b1011011010, 10'b0100101010, 10'b1100011100, 10'b1100010011, 10'b1101010001, 10'b0010101110,
            10'b1011011001, 10'b0100101001, 10'b1100011010, 10'b1100011010, 10'b1101010011, 10'b0010101100, 10'b1010011110, 10'b1010010001,
            10'b1100011001, 10'b1100011001, 10'b1101011010, 10'b0010101010, 10'b1010011100, 10'b1010010011, 10'b0110011110, 10'b0110010001,
            10'b1101011001, 10'b0010101001, 10'b1010011010, 10'b1010011010, 10'b0110011100, 10'b0110010011, 10'b1110001110, 10'b0001110001,
            10'b1010011001, 10'b1010011001, 10'b0110011010, 10'b0110011010, 10'b1110001100, 10'b0001110011, 10'b1110010001, 10'b0001101110,
            10'b0110011001, 10'b0110011001, 10'b1110001010, 10'b0001111010, 10'b1110010011, 10'b0001101100, 10'b1001011110, 10'b1001010001,
            10'b1110001001, 10'b0001111001, 10'b1110011010, 10'b0001101010, 10'b1001011100, 10'b1001010011, 10'b0101011110, 10'b0101010001,
            10'b1110011001, 10'b0001101001, 10'b1001011010, 10'b1001011010, 10'b0101011100, 10'b0101010011, 10'b1101001110, 10'b1101001000,
            10'b1001011001, 10'b1001011001, 10'b0101011010, 10'b0101011010, 10'b1101001100, 10'b1101000011, 10'b0011011110, 10'b0011010001,
            10'b0101011001, 10'b0101011001, 10'b1101001010, 10'b1101001010, 10'b0011011100, 10'b0011010011, 10'b1011001110, 10'b1011001000,
            10'b1101001001, 10'b1101001001, 10'b0011011010, 10'b0011011010, 10'b1011001100, 10'b1011000011, 10'b0111001110, 10'b0111001000,
            10'b0011011001, 10'b0011011001, 10'b1011001010, 10'b1011001010, 10'b0111001100, 10'b0111000011, 10'b0101110001, 10'b1010001110,
            10'b1011001001, 10'b1011001001, 10'b0111001010, 10'b0111001010, 10'b0101110011, 10'b1010001100, 10'b0110110001, 10'b1001001110,
            10'b0111001001, 10'b0111001001, 10'b0101111010, 10'b1010001010, 10'b0110110011, 10'b1001001100, 10'b1000110111, 10'b1000110001,
            10'b0101111001, 10'b1010001001, 10'b0110111010, 10'b1001001010, 10'b1000111100, 10'b1000110011, 10'b0100110111, 10'b0100110001,
            10'b0110111001, 10'b1001001001, 10'b1000111010, 10'b1000111010, 10'b0100111100, 10'b0100110011, 10'b1100101110, 10'b1100100001,
            10'b1000111001, 10'b1000111001, 10'b0100111010, 10'b0100111010, 10'b1100101100, 10'b1100100011, 10'b0010110111, 10'b0010110001,
            10'b0100111001, 10'b0100111001, 10'b1100101010, 10'b1100101010, 10'b0010111100, 10'b0010110011, 10'b1010101110, 10'b1010100001,
            10'b1100101001, 10'b1100101001, 10'b0010111010, 10'b0010111010, 10'b1010101100, 10'b1010100011, 10'b0110101110, 10'b0110100001,
            10'b0010111001, 10'b0010111001, 10'b1010101010, 10'b1010101010, 10'b0110101100, 10'b0110100011, 10'b1110100001, 10'b0001011110,
            10'b1010101001, 10'b1010101001, 10'b0110101010, 10'b0110101010, 10'b1110100011, 10'b0001011100, 10'b1100110001, 10'b0011001110,
            10'b0110101001, 10'b0110101001, 10'b1110101010, 10'b0001011010, 10'b1100110011, 10'b0011001100, 10'b1001101110, 10'b1001100001,
            10'b1110101001, 10'b0001011001, 10'b1100111010, 10'b0011001010, 10'b1001101100, 10'b1001100011, 10'b0101101110, 10'b0101100001,
            10'b1100111001, 10'b0011001001, 10'b1001101010, 10'b1001101010, 10'b0101101100, 10'b0101100011, 10'b1101100001, 10'b0010011110,
            10'b1001101001, 10'b1001101001, 10'b0101101010, 10'b0101101010, 10'b1101100011, 10'b0010011100, 10'b0011101110, 10'b0011100001,
            10'b0101101001, 10'b0101101001, 10'b1101101010, 10'b0010011010, 10'b0011101100, 10'b0011100011, 10'b1011100001, 10'b0100011110,
            10'b1101101001, 10'b0010011001, 10'b0011101010, 10'b0011101010, 10'b1011100011, 10'b0100011100, 10'b0111100001, 10'b1000011110,
            10'b0011101001, 10'b0011101001, 10'b1011101010, 10'b0100011010, 10'b0111100011, 10'b1000011100, 10'b1010110001, 10'b0101001110,
            10'b1011101001, 10'b0100011001, 10'b0111101010, 10'b1000011010, 10'b1010110011, 10'b0101001100, 10'b1001110010, 10'b0110001101,
            10'b0111101001, 10'b1000011001, 10'b1010111010, 10'b0101001010, 10'b1001110101, 10'b0110000101, 10'b0111010110, 10'b1000100110,
            10'b1010111001, 10'b0101001001, 10'b1001110110, 10'b0110000110, 10'b0111010101, 10'b1000100101, 10'b1011010110, 10'b0100100110
        };
        begin
            $display("Running Test: Random data Symbols");
            decoder_valid_in <= 0;
            decoder_in <= 10'b0;
            reset_in <= 1;
            control_in <= 0;

            @(posedge clk_in);
            @(posedge clk_in);

            for (i = 0; i < 512; i++) begin
                @(posedge clk_in);
                decoder_in <= allowed_values[$urandom_range(0, 511)];
                reset_in <= 0;
                control_in <= 0;
                decoder_valid_in <= 1;
            end

            @(posedge clk_in);
            decoder_valid_in <= 0;
            control_in <= 0;
            decoder_in <= 10'b0;
        end
    endtask

    task test_incremental_data_symbol();
        logic [9:0] allowed_values [0:23] = '{
            10'h274, 10'h1d4, 10'h2d4, 10'h31b, 10'h0ab, 10'h294, 10'h19b, 10'h074,
            10'h394, 10'h25b, 10'h154, 10'h34b, 10'h0d4, 10'h2cb, 10'h1c4, 10'h174,
            10'h1b4, 10'h23b, 10'h134, 10'h32b, 10'h0b4, 10'h2ab, 10'h1a4, 10'h3a4
        };
        begin
            $display("Running Test: incremental data Symbols");
            decoder_valid_in <= 0;
            decoder_in <= 10'b0;
            reset_in <= 1;
            control_in <= 0;

            @(posedge clk_in);
            @(posedge clk_in);

            for (i = 0; i < 24; i++) begin
                @(posedge clk_in);
                decoder_in <= allowed_values[i];
                reset_in <= 0;
                control_in <= 0;
                decoder_valid_in <= 1;
            end

            @(posedge clk_in);
            decoder_valid_in <= 0;
            control_in <= 0;
            decoder_in <= 10'b0;
        end
    endtask

endmodule
