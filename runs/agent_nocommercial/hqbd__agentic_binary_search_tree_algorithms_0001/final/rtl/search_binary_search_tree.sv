module delete_node_binary_search_tree #(
    parameter DATA_WIDTH = 16,         // Width of the data
    parameter ARRAY_SIZE = 5           // Maximum number of elements in the BST
) (

    input clk,                         // Clock signal
    input reset,                       // Reset signal
    input start,                       // Start signal to initiate the deletion
    input [DATA_WIDTH-1:0] delete_key, // Key to delete from the BST
    input [$clog2(ARRAY_SIZE):0] root, // Root node of the BST
    input [ARRAY_SIZE*DATA_WIDTH-1:0] keys, // Node keys in the BST
    input [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] left_child, // Left child pointers
    input [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] right_child, // Right child pointers
    output reg [$clog2(ARRAY_SIZE):0] key_position, // Sorted position of the deleted key
    output reg complete_deletion,      // Signal indicating deletion completion
    output reg delete_invalid,         // Signal indicating an invalid delete operation
    output reg [ARRAY_SIZE*DATA_WIDTH-1:0] modified_keys,
    output reg [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] modified_left_child,
    output reg [ARRAY_SIZE*($clog2(ARRAY_SIZE)+1)-1:0] modified_right_child
);

    localparam PTR_WIDTH = $clog2(ARRAY_SIZE) + 1;
    localparam COUNT_WIDTH = (ARRAY_SIZE > 1) ? $clog2(ARRAY_SIZE) : 1;
    localparam [DATA_WIDTH-1:0] INVALID_KEY = {DATA_WIDTH{1'b1}};
    localparam [PTR_WIDTH-1:0] INVALID_POINTER = {PTR_WIDTH{1'b1}};
    localparam [PTR_WIDTH-1:0] ARRAY_SIZE_LIMIT = ARRAY_SIZE;

    // Parameters for FSM states
    parameter S_IDLE = 3'b000,
              S_INIT = 3'b001,
              S_SEARCH_LEFT = 3'b010,
              S_SEARCH_LEFT_RIGHT = 3'b011,
              S_DELETE = 3'b100,
              S_DELETE_COMPLETE = 3'b101,
              S_FIND_INORDER_SUCCESSOR = 3'b110;

    reg [2:0] search_state;
    reg completion_hold;

    // Variables used by the search and deletion datapath
    reg [PTR_WIDTH-1:0] position;
    reg found;
    reg left_done, right_done;

    reg [ARRAY_SIZE*PTR_WIDTH-1:0] left_stack;
    reg [ARRAY_SIZE*PTR_WIDTH-1:0] right_stack;
    reg [COUNT_WIDTH-1:0] sp_left;
    reg [COUNT_WIDTH-1:0] sp_right;

    reg [PTR_WIDTH-1:0] current_left_node;
    reg [PTR_WIDTH-1:0] current_right_node;

    reg [COUNT_WIDTH-1:0] left_output_index;
    reg [COUNT_WIDTH-1:0] right_output_index;

    reg [PTR_WIDTH-1:0] node_index;
    reg [PTR_WIDTH-1:0] successor_index;
    reg [PTR_WIDTH-1:0] successor_parent_index;

    reg [ARRAY_SIZE*DATA_WIDTH-1:0] work_keys;
    reg [ARRAY_SIZE*PTR_WIDTH-1:0] work_left_child;
    reg [ARRAY_SIZE*PTR_WIDTH-1:0] work_right_child;

    reg [PTR_WIDTH-1:0] target_left;
    reg [PTR_WIDTH-1:0] target_right;
    reg [PTR_WIDTH-1:0] successor_left;

    integer i;

    function automatic node_valid;
        input [PTR_WIDTH-1:0] node_pointer;
        begin
            if (node_pointer == INVALID_POINTER)
                node_valid = 1'b0;
            else if (node_pointer >= ARRAY_SIZE_LIMIT)
                node_valid = 1'b0;
            else
                node_valid = (work_keys[node_pointer*DATA_WIDTH +: DATA_WIDTH] != INVALID_KEY);
        end
    endfunction

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            search_state <= S_IDLE;
            completion_hold <= 0;
            found <= 0;
            position <= INVALID_POINTER;
            complete_deletion <= 0;
            key_position <= INVALID_POINTER;
            delete_invalid <= 0;
            left_output_index <= 0;
            right_output_index <= 0;
            sp_left <= 0;
            sp_right <= 0;
            left_done <= 0;
            right_done <= 0;
            current_left_node <= INVALID_POINTER;
            current_right_node <= INVALID_POINTER;
            node_index <= INVALID_POINTER;
            successor_index <= INVALID_POINTER;
            successor_parent_index <= INVALID_POINTER;
            target_left <= INVALID_POINTER;
            target_right <= INVALID_POINTER;
            successor_left <= INVALID_POINTER;
            left_stack <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
            right_stack <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
            work_keys <= {ARRAY_SIZE*DATA_WIDTH{1'b1}};
            work_left_child <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
            work_right_child <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
            modified_keys <= {ARRAY_SIZE*DATA_WIDTH{1'b1}};
            modified_left_child <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
            modified_right_child <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
        end else begin
            case (search_state)
                S_IDLE: begin
                    complete_deletion <= 0;
                    delete_invalid <= 0;
                    key_position <= INVALID_POINTER;
                    position <= INVALID_POINTER;
                    found <= 0;
                    left_done <= 0;
                    right_done <= 0;
                    left_output_index <= 0;
                    right_output_index <= 0;
                    sp_left <= 0;
                    sp_right <= 0;
                    current_left_node <= INVALID_POINTER;
                    current_right_node <= INVALID_POINTER;
                    node_index <= INVALID_POINTER;
                    successor_index <= INVALID_POINTER;
                    successor_parent_index <= INVALID_POINTER;
                    modified_keys <= {ARRAY_SIZE*DATA_WIDTH{1'b1}};
                    modified_left_child <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
                    modified_right_child <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};

                    if (start) begin
                        work_keys <= keys;
                        work_left_child <= left_child;
                        work_right_child <= right_child;
                        left_stack <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
                        right_stack <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
                        search_state <= S_INIT;
                    end
                end

                S_INIT: begin
                    if (node_valid(root)) begin
                        if (delete_key == work_keys[root*DATA_WIDTH +: DATA_WIDTH]) begin
                            found <= 1;
                            node_index <= root;
                            if (!node_valid(work_left_child[root*PTR_WIDTH +: PTR_WIDTH])) begin
                                position <= 0;
                                search_state <= S_DELETE;
                            end else begin
                                current_left_node <= work_left_child[root*PTR_WIDTH +: PTR_WIDTH];
                                search_state <= S_SEARCH_LEFT;
                            end
                        end else if (work_keys[root*DATA_WIDTH +: DATA_WIDTH] > delete_key) begin
                            current_left_node <= work_left_child[root*PTR_WIDTH +: PTR_WIDTH];
                            search_state <= S_SEARCH_LEFT;
                        end else begin
                            current_left_node <= work_left_child[root*PTR_WIDTH +: PTR_WIDTH];
                            current_right_node <= work_right_child[root*PTR_WIDTH +: PTR_WIDTH];
                            search_state <= S_SEARCH_LEFT_RIGHT;
                        end
                    end else begin
                        found <= 0;
                        search_state <= S_DELETE_COMPLETE;
                    end
                end

                S_SEARCH_LEFT: begin
                    if (node_valid(current_left_node)) begin
                        left_stack[sp_left*PTR_WIDTH +: PTR_WIDTH] <= current_left_node;
                        sp_left <= sp_left + 1;
                        current_left_node <= work_left_child[current_left_node*PTR_WIDTH +: PTR_WIDTH];
                    end else if (sp_left > 0) begin
                        sp_left <= sp_left - 1;
                        if (delete_key == work_keys[left_stack[(sp_left - 1)*PTR_WIDTH +: PTR_WIDTH]*DATA_WIDTH +: DATA_WIDTH]) begin
                            found <= 1;
                            node_index <= left_stack[(sp_left - 1)*PTR_WIDTH +: PTR_WIDTH];
                            position <= left_output_index;
                            search_state <= S_DELETE;
                        end
                        left_output_index <= left_output_index + 1;
                        current_left_node <= work_right_child[left_stack[(sp_left - 1)*PTR_WIDTH +: PTR_WIDTH]*PTR_WIDTH +: PTR_WIDTH];
                    end else begin
                        left_done <= 1;
                        if (found == 1) begin
                            position <= left_output_index;
                            search_state <= S_DELETE;
                        end else begin
                            search_state <= S_DELETE_COMPLETE;
                        end
                    end
                end

                S_SEARCH_LEFT_RIGHT: begin
                    if (!left_done && node_valid(current_left_node)) begin
                        left_stack[sp_left*PTR_WIDTH +: PTR_WIDTH] <= current_left_node;
                        sp_left <= sp_left + 1;
                        current_left_node <= work_left_child[current_left_node*PTR_WIDTH +: PTR_WIDTH];
                    end else if (!left_done && sp_left > 0) begin
                        sp_left <= sp_left - 1;
                        left_output_index <= left_output_index + 1;
                        current_left_node <= work_right_child[left_stack[(sp_left - 1)*PTR_WIDTH +: PTR_WIDTH]*PTR_WIDTH +: PTR_WIDTH];
                    end else if (!left_done) begin
                        left_done <= 1;
                    end

                    if (!found) begin
                        if (!right_done && node_valid(current_right_node)) begin
                            right_stack[sp_right*PTR_WIDTH +: PTR_WIDTH] <= current_right_node;
                            sp_right <= sp_right + 1;
                            current_right_node <= work_left_child[current_right_node*PTR_WIDTH +: PTR_WIDTH];
                        end else if (!right_done && sp_right > 0) begin
                            sp_right <= sp_right - 1;
                            if (delete_key == work_keys[right_stack[(sp_right - 1)*PTR_WIDTH +: PTR_WIDTH]*DATA_WIDTH +: DATA_WIDTH]) begin
                                found <= 1;
                                node_index <= right_stack[(sp_right - 1)*PTR_WIDTH +: PTR_WIDTH];
                            end
                            right_output_index <= right_output_index + 1;
                            current_right_node <= work_right_child[right_stack[(sp_right - 1)*PTR_WIDTH +: PTR_WIDTH]*PTR_WIDTH +: PTR_WIDTH];
                        end else if (!right_done) begin
                            right_done <= 1;
                        end
                    end else if (left_done) begin
                        position <= left_output_index + right_output_index;
                        search_state <= S_DELETE;
                    end

                    if (right_done && left_done && !found) begin
                        search_state <= S_DELETE_COMPLETE;
                    end
                end

                S_DELETE: begin
                    target_left = work_left_child[node_index*PTR_WIDTH +: PTR_WIDTH];
                    target_right = work_right_child[node_index*PTR_WIDTH +: PTR_WIDTH];

                    if (!node_valid(target_left) && !node_valid(target_right)) begin
                        work_keys[node_index*DATA_WIDTH +: DATA_WIDTH] <= INVALID_KEY;
                        work_left_child[node_index*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;
                        work_right_child[node_index*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;

                        for (i = 0; i < ARRAY_SIZE; i = i + 1) begin
                            if (i != node_index) begin
                                if (work_left_child[i*PTR_WIDTH +: PTR_WIDTH] == node_index)
                                    work_left_child[i*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;
                                if (work_right_child[i*PTR_WIDTH +: PTR_WIDTH] == node_index)
                                    work_right_child[i*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;
                            end
                        end

                        search_state <= S_DELETE_COMPLETE;
                    end else if (node_valid(target_left) && !node_valid(target_right)) begin
                        work_keys[node_index*DATA_WIDTH +: DATA_WIDTH] <= work_keys[target_left*DATA_WIDTH +: DATA_WIDTH];
                        work_left_child[node_index*PTR_WIDTH +: PTR_WIDTH] <= work_left_child[target_left*PTR_WIDTH +: PTR_WIDTH];
                        if (node_valid(work_right_child[target_left*PTR_WIDTH +: PTR_WIDTH]))
                            work_right_child[node_index*PTR_WIDTH +: PTR_WIDTH] <= work_right_child[target_left*PTR_WIDTH +: PTR_WIDTH];

                        work_keys[target_left*DATA_WIDTH +: DATA_WIDTH] <= INVALID_KEY;
                        work_left_child[target_left*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;
                        work_right_child[target_left*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;
                        search_state <= S_DELETE_COMPLETE;
                    end else if (!node_valid(target_left) && node_valid(target_right)) begin
                        work_keys[node_index*DATA_WIDTH +: DATA_WIDTH] <= work_keys[target_right*DATA_WIDTH +: DATA_WIDTH];
                        work_right_child[node_index*PTR_WIDTH +: PTR_WIDTH] <= work_right_child[target_right*PTR_WIDTH +: PTR_WIDTH];
                        if (node_valid(work_left_child[target_right*PTR_WIDTH +: PTR_WIDTH]))
                            work_left_child[node_index*PTR_WIDTH +: PTR_WIDTH] <= work_left_child[target_right*PTR_WIDTH +: PTR_WIDTH];

                        work_keys[target_right*DATA_WIDTH +: DATA_WIDTH] <= INVALID_KEY;
                        work_left_child[target_right*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;
                        work_right_child[target_right*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;
                        search_state <= S_DELETE_COMPLETE;
                    end else begin
                        successor_index <= target_right;
                        successor_parent_index <= node_index;
                        search_state <= S_FIND_INORDER_SUCCESSOR;
                    end
                end

                S_FIND_INORDER_SUCCESSOR: begin
                    successor_left = work_left_child[successor_index*PTR_WIDTH +: PTR_WIDTH];

                    if (node_valid(successor_left)) begin
                        successor_parent_index <= successor_index;
                        successor_index <= successor_left;
                        search_state <= S_FIND_INORDER_SUCCESSOR;
                    end else begin
                        work_keys[node_index*DATA_WIDTH +: DATA_WIDTH] <= work_keys[successor_index*DATA_WIDTH +: DATA_WIDTH];

                        if (successor_parent_index == node_index)
                            work_right_child[node_index*PTR_WIDTH +: PTR_WIDTH] <= work_right_child[successor_index*PTR_WIDTH +: PTR_WIDTH];
                        else
                            work_left_child[successor_parent_index*PTR_WIDTH +: PTR_WIDTH] <= work_right_child[successor_index*PTR_WIDTH +: PTR_WIDTH];

                        work_keys[successor_index*DATA_WIDTH +: DATA_WIDTH] <= INVALID_KEY;
                        work_left_child[successor_index*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;
                        work_right_child[successor_index*PTR_WIDTH +: PTR_WIDTH] <= INVALID_POINTER;
                        search_state <= S_DELETE_COMPLETE;
                    end
                end

                S_DELETE_COMPLETE: begin
                    if (!completion_hold) begin
                        if (!found) begin
                            complete_deletion <= 0;
                            key_position <= INVALID_POINTER;
                            delete_invalid <= 1;
                        end else begin
                            complete_deletion <= 1;
                            key_position <= position;
                            delete_invalid <= 0;
                            modified_keys <= work_keys;
                            modified_left_child <= work_left_child;
                            modified_right_child <= work_right_child;
                        end
                        completion_hold <= 1;
                    end else begin
                        complete_deletion <= 0;
                        delete_invalid <= 0;
                        key_position <= INVALID_POINTER;
                        modified_keys <= {ARRAY_SIZE*DATA_WIDTH{1'b1}};
                        modified_left_child <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
                        modified_right_child <= {ARRAY_SIZE*PTR_WIDTH{1'b1}};
                        completion_hold <= 0;
                        search_state <= S_IDLE;
                    end
                end

                default: begin
                    search_state <= S_IDLE;
                end
            endcase
        end
    end

endmodule
