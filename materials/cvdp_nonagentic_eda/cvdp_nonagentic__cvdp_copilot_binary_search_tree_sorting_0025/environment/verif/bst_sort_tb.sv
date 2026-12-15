module tb_bst_sorter;

    // Parameters
    parameter DATA_WIDTH = 32;
    parameter ARRAY_SIZE = 15;

    // DUT Signals
    logic clk;
    logic reset;
    logic start;
    logic [ARRAY_SIZE*DATA_WIDTH-1:0] data_in;
    logic done;
    logic [ARRAY_SIZE*DATA_WIDTH-1:0] sorted_out;

    // Instantiate DUT
    binary_search_tree_sort #(
        .DATA_WIDTH(DATA_WIDTH),
        .ARRAY_SIZE(ARRAY_SIZE)
    ) dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .data_in(data_in),
        .done(done),
        .sorted_out(sorted_out)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk; // 10ns clock period

    // Testbench Variables
    reg [ARRAY_SIZE*DATA_WIDTH-1:0] input_array;
    reg [ARRAY_SIZE*DATA_WIDTH-1:0] expected_output;
    reg [ARRAY_SIZE*DATA_WIDTH-1:0] ordered_array;

    // Reset Task
    task reset_dut;
        begin
            reset = 1;
            @(posedge clk);
            @(posedge clk);
            reset = 0;
        end
    endtask


    // Sort Array (Reference Model)
    task sort_array;
        input reg [ARRAY_SIZE*DATA_WIDTH-1:0] input_array;
        output reg [ARRAY_SIZE*DATA_WIDTH-1:0] sorted_array;
        integer i, j;
        reg [DATA_WIDTH-1:0] temp;
        begin
            sorted_array = input_array;
            for (i = 0; i < ARRAY_SIZE; i++) begin
                for (j = i + 1; j < ARRAY_SIZE; j++) begin
                    if (sorted_array[i*DATA_WIDTH +: DATA_WIDTH] > sorted_array[j*DATA_WIDTH +: DATA_WIDTH]) begin
                        temp = sorted_array[i*DATA_WIDTH +: DATA_WIDTH];
                        sorted_array[i*DATA_WIDTH +: DATA_WIDTH] = sorted_array[j*DATA_WIDTH +: DATA_WIDTH];
                        sorted_array[j*DATA_WIDTH +: DATA_WIDTH] = temp;
                    end
                end
            end
        end
    endtask

    // Test Procedure
    task run_test;
        input string test_name;
        input reg [ARRAY_SIZE*DATA_WIDTH-1:0] test_data;
        integer i;
        integer cycle_count;
        begin
            $display("Running Test: %s", test_name);

            data_in = test_data; 

            // Wait for some time after one data_in is sorted to avoid start and 
            // done to be set at the same clock cycle
            repeat(3) @(posedge clk);

            // Start the sorting by setting start for one clock cycle
            start = 1;
            @(posedge clk);
            start = 0;

            // Wait until the array has been sorted - done signal is set
            @(posedge done);

            // Wait for some time
            #10;

            // For debugging
            for (i = 0; i < ARRAY_SIZE; i = i + 1) begin
                $display("test_data input:%d",test_data[i*DATA_WIDTH +: DATA_WIDTH]);
            end
 
            for (i = 0; i < ARRAY_SIZE; i = i + 1) begin
                $display("actual output: %d", sorted_out[i*DATA_WIDTH +: DATA_WIDTH]);
            end

        end
    endtask

    // Main Testbench Process
    initial begin
        integer i, j;
        integer seed;
        integer random_value;

        // Initialize signals
        reset = 0;
        start = 0;
        data_in = 0;

        
        // Reset DUT
        reset_dut();

        $display("ARRAY_SIZE:%d, DATA_WIDTH:%d",ARRAY_SIZE, DATA_WIDTH );

        // Test 1 - random values
        for (i = 0; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(0, 2**(DATA_WIDTH)-1);  
        end

        run_test("Test case 1", input_array);

        // Test 2: Skewed tree  
        for (i = 0; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(0, 2**(DATA_WIDTH)-1);  
        end

        // Sort the array to be constructed as Skewed tree
        sort_array(input_array, ordered_array);

        run_test("Test case 2", ordered_array);

        // Test 3: Skewed tree
        for (i = 0; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(0, 2**(DATA_WIDTH)-1);  
        end

        // Sort the array to be constructed as Skewed tree
        sort_array(input_array, ordered_array);

        // Reverse the sorting process
        for (i = 0; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = ordered_array[(ARRAY_SIZE - i - 1)*DATA_WIDTH +: DATA_WIDTH];
        end

        run_test("Test case 3", input_array);
     

        // Test 4: Duplicates
        random_value = $urandom_range(0, 2**(DATA_WIDTH)-1);  
        for (i = 0; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = random_value;  
        end

        run_test("Test case 4", input_array);

        // Test 5 set: Random values
        for (j = 0; j < 50; j++) begin

            for (i = 0; i < ARRAY_SIZE; i++) begin
                input_array[i*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(0, 2**(DATA_WIDTH)-1);  
            end

            run_test("Test case set 5", input_array);
        end

        reset_dut();
        #10;

        // Test 6: min/max alternating values
        for (i = 0; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = (i % 2 == 0) ? 0 : (1 << DATA_WIDTH) - 1;  
        end
        run_test("Test case 6", input_array);

        // Test 7: max values
        for (i = 0; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = 2**(DATA_WIDTH)-1;  
        end
        run_test("Test case 7", input_array);

        // Test 8: all zeros
        for (i = 0; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = 0;  
        end
        run_test("Test case 8", input_array);

        // Test 9: root as max/2 and above
        random_value = $urandom_range(2**(DATA_WIDTH)/2, 2**(DATA_WIDTH)-1);
        input_array[0*DATA_WIDTH +: DATA_WIDTH] = random_value; 
        for (i = 1; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(0, random_value);  
        end
        run_test("Test case 9", input_array);

        // Test 10 : root as max/2 and below
        random_value = $urandom_range(0, 2**(DATA_WIDTH)/2); 
        input_array[0*DATA_WIDTH +: DATA_WIDTH] = random_value;
        for (i = 1; i < ARRAY_SIZE; i++) begin
            input_array[i*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(random_value, 2**(DATA_WIDTH)-1);  
        end
        run_test("Test case 10", input_array);

        $display("All Tests Completed.");
        $finish;
    end

    // -------------------------------------------------------------------------
    // Dump waveforms to a file for analysis
    // Generate a VCD (Value Change Dump) file named "test.vcd" for post-simulation analysis.
    // The dumpvars command tracks all signals in the simulation.
    // -------------------------------------------------------------------------
    initial begin
        $dumpfile("test.vcd");          
        $dumpvars(0, tb_bst_sorter); 
    end

endmodule