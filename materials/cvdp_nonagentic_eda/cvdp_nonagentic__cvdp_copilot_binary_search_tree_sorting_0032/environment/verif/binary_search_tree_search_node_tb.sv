module binary_search_tree_search_node_tb;

    parameter DATA_WIDTH = 16;
    parameter ARRAY_SIZE = 15;

    // Inputs
    reg clk;
    reg reset;
    reg start;
    reg [DATA_WIDTH-1:0] search_key;
    reg [$clog2(ARRAY_SIZE):0] root;
    reg [ARRAY_SIZE*DATA_WIDTH-1:0] keys;
    reg [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] left_child;
    reg [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] right_child;
    reg [ARRAY_SIZE*DATA_WIDTH-1:0] keys_input;
    reg [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] left_child_input;
    reg [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] right_child_input;

    reg [DATA_WIDTH-1:0] input_array [ARRAY_SIZE-1:0];

    // Outputs
    wire [$clog2(ARRAY_SIZE):0] key_position;
    wire complete_found;
    wire search_invalid;
    wire done;
    reg done_bst;
    reg start_bst;


    // Instantiate the search_binary_search_tree module
    search_binary_search_tree #(
        .DATA_WIDTH(DATA_WIDTH),
        .ARRAY_SIZE(ARRAY_SIZE)
    ) dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .search_key(search_key),
        .root(root),
        .keys(keys),
        .left_child(left_child),
        .right_child(right_child),
        .key_position(key_position),
        .complete_found(complete_found),
        .search_invalid(search_invalid)
    );

    // Instantiate the BST_SUB_TREE module to generate BST
    reg [ARRAY_SIZE*DATA_WIDTH-1:0] data_in;
    reg [ARRAY_SIZE*DATA_WIDTH-1:0] random_data;
    reg [ARRAY_SIZE*DATA_WIDTH-1:0] ordered_array;

    BST_SUB_TREE #(
        .DATA_WIDTH(DATA_WIDTH),
        .ARRAY_SIZE(ARRAY_SIZE)
    ) bst_generator (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .start(start_bst),
        .keys(keys_input),
        .left_child(left_child_input),
        .right_child(right_child_input),
        .done(done_bst)
    );



    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // Clock period of 10 units
    end

    // Reset generation
    initial begin
        reset = 0;
        #20 reset = 1;

        # 20 reset = 0;
    end

    // Function to generate a random number not in an excluded list
    function int generate_unique_random(logic [ARRAY_SIZE*DATA_WIDTH-1:0] excluded_values);
        int rand_num, is_excluded, i;
        do begin
            rand_num = $urandom_range(0, (2**DATA_WIDTH)-1);
            is_excluded = 0;
            for( i=0; i<ARRAY_SIZE; i++) begin
                if (rand_num == excluded_values[i*DATA_WIDTH +: DATA_WIDTH]) begin
                    is_excluded = 1;
                    break;
            end
            end
        end while (is_excluded);
        return rand_num;
    endfunction


     // Sort Array 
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
        input reg [DATA_WIDTH-1:0] key_input;
        input reg [ARRAY_SIZE*DATA_WIDTH-1:0] keys;
        input reg not_valid;

        integer i;
        int ref_position;

        begin

            repeat(3) @(posedge clk);

            $display("Running Test: %s", test_name);

            // Assign the key
            search_key = key_input; 

            // Start the searching of the node
            start = 1;
            @(posedge clk);
            start = 0;

            wait(complete_found || search_invalid);

            // For debugging
            for (i = 0; i < ARRAY_SIZE; i=i+1) begin
                $display("Input_data %d: %d", i, keys[i*DATA_WIDTH +: DATA_WIDTH]);
            end
            
            $display("complete_found: %b, search_invalid:%b", complete_found, search_invalid);

        end

    endtask

    // Test procedure
    initial begin
        int i, j;
        int random_index;
        int bst_type;
        reg [DATA_WIDTH-1:0] key_to_search;
        
        #100;

        for (j=0; j<60; j++) begin

            bst_type = $urandom_range(0, 4);

            for (i = 0; i < ARRAY_SIZE; i=i+1) begin
                random_data[i*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(0, 2**(DATA_WIDTH)-1);  
            end

            if (bst_type==0) begin
                $display("------------Input_data: Sorted Array--------------------------");
                sort_array(random_data, data_in);
            end else if (bst_type==1) begin
                $display("------------Input_data: Reverse Sorting Array-----------------");
                sort_array(random_data, ordered_array);
                // Reverse the sorting process
                for (i = 0; i < ARRAY_SIZE; i++) begin
                    data_in[i*DATA_WIDTH +: DATA_WIDTH] = ordered_array[(ARRAY_SIZE - i - 1)*DATA_WIDTH +: DATA_WIDTH];
                end
            end else if (bst_type==2) begin
                $display("--------------Input_data: Duplicate the Values----------------");
                // Duplicate the values
                for (i = 0; i < ARRAY_SIZE; i++) begin
                    data_in[i*DATA_WIDTH +: DATA_WIDTH] = random_data[0*DATA_WIDTH +: DATA_WIDTH];  
                end
            end else if (bst_type==3) begin
                $display("-----------------Input_data: All MAX values-------------------");
                // All Max values
                for (i = 0; i < ARRAY_SIZE; i++) begin
                    data_in[i*DATA_WIDTH +: DATA_WIDTH] = 2**(DATA_WIDTH)-1;  
                end
            end else begin
                $display("----------------Input_data: Random Values---------------------");
                data_in = random_data;
            end


            @(posedge clk);
            // start the BST 
            start_bst = 1;
            @(posedge clk);
            start_bst = 0;

            // wait for BST to be completed
            @(posedge done_bst);
            @(posedge clk);

            left_child = left_child_input;
            right_child = right_child_input;
            keys = keys_input;
            root = 0;

            //  To generate search_key with smaller larger value
            sort_array(data_in, random_data);
        
            if (bst_type != 2 && bst_type != 3) begin
                // Random values  
                for (i = 0; i < ARRAY_SIZE-3; i=i+1) begin  
                    random_index = $urandom_range(0, ARRAY_SIZE-1);
                    key_to_search = data_in[random_index*DATA_WIDTH +: DATA_WIDTH]; 
                    run_test("Random values ", key_to_search, data_in, 0);
                end

                // Lowest value
                key_to_search = random_data[0*DATA_WIDTH +: DATA_WIDTH]; 
                run_test("Lowest value", key_to_search, data_in, 0);
            end

            // Largest value
            key_to_search = random_data[(ARRAY_SIZE-1)*DATA_WIDTH +: DATA_WIDTH]; 
            run_test("Largest value", key_to_search, data_in, 0);

            // Key not present
            key_to_search = generate_unique_random(data_in);
            run_test("Not Valid", key_to_search, data_in, 1);

            repeat(3) @(posedge clk);

        end

        $display("----------------Empty Tree ---------------------");

        // Empty Tree 
        root = {($clog2(ARRAY_SIZE)+1){1'b1}}; // Null pointer
        for (i = 0; i < ARRAY_SIZE; i = i + 1) begin
            keys[i*DATA_WIDTH +: DATA_WIDTH] = 0;
            left_child[i*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] = {($clog2(ARRAY_SIZE)+1){1'b1}}; // Null pointer
            right_child[i*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] = {($clog2(ARRAY_SIZE)+1){1'b1}}; // Null pointer
        end

        key_to_search = $urandom_range(0, 2**DATA_WIDTH-1);
        run_test("Random values ", key_to_search, keys, 1);

        $display("---------special case to cover left skewed tree in right sub-tree ---------------------");

        data_in[0*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(((2**(DATA_WIDTH))-1)/4, ((2**(DATA_WIDTH))-1)/3);
        data_in[1*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(data_in[0*DATA_WIDTH +: DATA_WIDTH] + 1 , (2**(DATA_WIDTH)-1)/2);
        data_in[2*DATA_WIDTH +: DATA_WIDTH] = $urandom_range(data_in[0*DATA_WIDTH +: DATA_WIDTH] + 1 , data_in[1*DATA_WIDTH +: DATA_WIDTH] - 1);  

        for (i = 3; i < ARRAY_SIZE; i=i+1) begin
            data_in[i*DATA_WIDTH +: DATA_WIDTH] = data_in[(i-1)*DATA_WIDTH +: DATA_WIDTH] - 1;  
        end

        for (i = 0; i < ARRAY_SIZE; i=i+1) begin
            $display("Input:%d", data_in[i*DATA_WIDTH +: DATA_WIDTH]);
        end

        @(posedge clk);
        // start the BST 
        start_bst = 1;
        @(posedge clk);
        start_bst = 0;

        // wait for BST to be completed
        @(posedge done_bst);
        @(posedge clk);

        left_child = left_child_input;
        right_child = right_child_input;
        keys = keys_input;
        root = 0;

        random_index = $urandom_range(0, ARRAY_SIZE-1);
        key_to_search = data_in[random_index*DATA_WIDTH +: DATA_WIDTH]; 
        run_test("Random value ", key_to_search, data_in, 0);

        random_index = $urandom_range(0, ARRAY_SIZE-1);
        key_to_search = data_in[random_index*DATA_WIDTH +: DATA_WIDTH]; 
        run_test("Random value ", key_to_search, data_in, 0);

        $finish;
    end

    // Dump waveforms for analysis
    initial begin
        $dumpfile("test.vcd");
        $dumpvars(0, binary_search_tree_search_node_tb);
    end

endmodule


// BST_SUB_TREE Module: Constructs a binary search tree from the input array
module BST_SUB_TREE #(
    parameter DATA_WIDTH = 32,
    parameter ARRAY_SIZE = 15

) (
    input clk,
    input reset,
    input [ARRAY_SIZE*DATA_WIDTH-1:0] data_in, // Input array for constructing BST
    input reg start,
    output reg [ARRAY_SIZE*DATA_WIDTH-1:0] keys, // Node keys in the BST
    output reg [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] left_child, // Left child pointers
    output reg [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] right_child, // Right child pointers
    output reg done // Done signal
    
);
    // BST representation
    reg [ARRAY_SIZE*DATA_WIDTH-1:0] data_in_copy;

    // FSM states
    parameter IDLE = 3'b000, INIT = 3'b001, INSERT = 3'b010, TRAVERSE = 3'b011, COMPLETE = 3'b100;

    reg [2:0] state;
    reg [$clog2(ARRAY_SIZE):0] current_node;
    reg [$clog2(ARRAY_SIZE):0] next_free_node;
    reg [$clog2(ARRAY_SIZE):0] input_index;
    reg [DATA_WIDTH-1:0] temp_data;
    reg [$clog2(ARRAY_SIZE):0] root; // Root node pointer

    integer i;


    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset logic
            state <= IDLE;
            root <= {($clog2(ARRAY_SIZE)+1){1'b1}}; // Null pointer
            next_free_node <= 0;
            input_index <= 0;
            done <= 0;

            // Clear tree arrays
            for (i = 0; i < ARRAY_SIZE; i = i + 1) begin
                root <= {($clog2(ARRAY_SIZE)+1){1'b1}}; // Null pointer
                keys[i*DATA_WIDTH +: DATA_WIDTH] <= 0;
                left_child[i*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] <= {($clog2(ARRAY_SIZE)+1){1'b1}}; // Null pointer
                right_child[i*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] <= {($clog2(ARRAY_SIZE)+1){1'b1}}; // Null pointer
            end

        end else begin
            case (state)
                IDLE: begin
                    done <= 0;
                    root <= {($clog2(ARRAY_SIZE)+1){1'b1}}; // Null pointer
                    next_free_node <= 0;
                    input_index <= 0;
                    if (start) begin
                        for (i = 0; i < ARRAY_SIZE+1; i = i + 1) begin
                            keys[i*DATA_WIDTH +: DATA_WIDTH] <= 0;
                            left_child[i*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] <= {($clog2(ARRAY_SIZE)+1){1'b1}}; 
                            right_child[i*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] <= {($clog2(ARRAY_SIZE)+1){1'b1}};
                        end
                        // Load input data into input array
                        state <= INIT;
                        data_in_copy <= data_in;
                    end
                end

                INIT: begin
                    if (input_index < ARRAY_SIZE) begin
                        temp_data <= data_in_copy[input_index*DATA_WIDTH +: DATA_WIDTH]; 
                        input_index <= input_index + 1;
                        state <= INSERT;
                    end else begin
                        state <= COMPLETE;
                    end
                end

                INSERT: begin
                    if (root == {($clog2(ARRAY_SIZE)+1){1'b1}}) begin
                        // Tree is empty, insert at root
                        root <= next_free_node;
                        keys[next_free_node*DATA_WIDTH +: DATA_WIDTH] <= temp_data;
                        next_free_node <= next_free_node + 1; 
                        state <= INIT;
                    end else begin
                        // Traverse the tree to find the correct position
                        current_node <= root; 
                        state <= TRAVERSE;
                    end
                end

                TRAVERSE: begin      
                    if ((temp_data < keys[current_node*DATA_WIDTH +: DATA_WIDTH]) || (temp_data == keys[current_node*DATA_WIDTH +: DATA_WIDTH])) begin
                        if (left_child[current_node*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] == {($clog2(ARRAY_SIZE)+1){1'b1}}) begin 
                            left_child[current_node*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] <= next_free_node; 
                            keys[next_free_node*DATA_WIDTH +: DATA_WIDTH] <= temp_data;
                            next_free_node <= next_free_node + 1;
                            state <= INIT;
                        end else begin
                            current_node <= left_child[current_node*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)]; 
                        end
                    end else begin
                        if (right_child[current_node*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] == {($clog2(ARRAY_SIZE)+1){1'b1}}) begin 
                            right_child[current_node*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)] <= next_free_node; 
                            keys[next_free_node*DATA_WIDTH +: DATA_WIDTH] <= temp_data; 
                            next_free_node <= next_free_node + 1;
                            state <= INIT;
                        end else begin
                            current_node <= right_child[current_node*($clog2(ARRAY_SIZE)+1) +: ($clog2(ARRAY_SIZE)+1)]; 
                        end
                    end
                end

               COMPLETE: begin
                    // Tree construction complete
                    state <= IDLE;
                    done <= 1;
                end

                default: begin
                    state <= IDLE; // Default behavior for top-level FSM
                end

            endcase
        end
    end
endmodule