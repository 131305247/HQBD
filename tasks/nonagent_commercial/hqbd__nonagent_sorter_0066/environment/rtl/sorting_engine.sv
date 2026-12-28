module sorting_engine #(parameter WIDTH = 8)(
    input                     clk,
    input                     rst,
    input                     start,      // Start the sort when start=1
    input  [8*WIDTH-1:0]      in_data,    // 8 inputs, each WIDTH bits
    output reg                done,
    output reg [8*WIDTH-1:0]  out_data    // 8 outputs, sorted in_data ascending order
);

    //////////////////////////////////////////////////////////////////////////
    // FSM States
    //////////////////////////////////////////////////////////////////////////
    localparam  START = 3'b000,
                SETUP = 3'b001,
                SORT  = 3'b010,
                DONE  = 3'b011;

    reg [2:0] state;   // Current FSM state
    reg [2:0] step;    // Step counter within the SORT state

    // An 8-element array for local sorting
    // Each element is WIDTH bits
    reg [WIDTH-1:0] d [0:7];

    integer i;  // For loops

    //////////////////////////////////////////////////////////////////////////
    // Synchronous FSM
    //////////////////////////////////////////////////////////////////////////
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= START;
            step      <= 3'd0;
            done      <= 1'b0;
            out_data  <= {8*WIDTH{1'b0}};
            // Initialize 'd' array
            for (i = 0; i < 8; i = i + 1) begin
                d[i]  <= {WIDTH{1'b0}};
            end
        end
        else begin
            case (state)
                //////////////////////////////////////////////////////////////////
                // START: Wait for start to go high. Then move to SETUP.
                //////////////////////////////////////////////////////////////////
                START: begin
                    done <= 1'b0;
                    if (start) begin
                        state <= SETUP;
                        step  <= 3'd0;
                    end
                    else begin
                        state <= START; // remain
                    end
                end

                //////////////////////////////////////////////////////////////////
                // SETUP: Copy the 8 inputs into d[0..7]. Then go to SORT.
                //////////////////////////////////////////////////////////////////
                SETUP: begin
                    for (i = 0; i < 8; i = i + 1) begin
                        d[i] <= in_data[(i+1)*WIDTH - 1 -: WIDTH];
                    end
                    step  <= 3'd0;
                    state <= SORT;
                end

                //////////////////////////////////////////////////////////////////
                // SORT: Perform the bitonic compare-swap sequence (6 steps).
                //////////////////////////////////////////////////////////////////
                SORT: begin
                    case (step)
                        // Step 0:
                        //   (0,1), (2,3), (4,5), (6,7)
                        3'd0: begin
                            if (d[0] > d[1]) begin
                                d[0] <= d[1];
                                d[1] <= d[0];
                            end
                            if (d[2] < d[3]) begin
                                d[2] <= d[3];
                                d[3] <= d[2];
                            end
                            if (d[4] > d[5]) begin
                                d[4] <= d[5];
                                d[5] <= d[4];
                            end
                            if (d[6] < d[7]) begin
                                d[6] <= d[7];
                                d[7] <= d[6];
                            end
                            step <= step + 1'b1;
                        end

                        // Step 1:
                        //   (0,2), (1,3), (4,6), (5,7)
                        3'd1: begin
                            if (d[0] > d[2]) begin
                                d[0] <= d[2];
                                d[2] <= d[0];
                            end
                            if (d[1] > d[3]) begin
                                d[1] <= d[3];
                                d[3] <= d[1];
                            end
                            if (d[4] < d[6]) begin
                                d[4] <= d[6];
                                d[6] <= d[4];
                            end
                            if (d[5] < d[7]) begin
                                d[5] <= d[7];
                                d[7] <= d[5];
                            end
                            step <= step + 1'b1;
                        end

                        // Step 2:
                        //   (0,1), (2,3), (4,5), (6,7)
                        3'd2: begin
                            if (d[0] > d[1]) begin
                                d[0] <= d[1];
                                d[1] <= d[0];
                            end
                            if (d[2] > d[3]) begin
                                d[2] <= d[3];
                                d[3] <= d[2];
                            end
                            if (d[4] < d[5]) begin
                                d[4] <= d[5];
                                d[5] <= d[4];
                            end
                            if (d[6] < d[7]) begin
                                d[6] <= d[7];
                                d[7] <= d[6];
                            end
                            step <= step + 1'b1;
                        end

                        // Step 3:
                        //   (0,4), (1,5), (2,6), (3,7)
                        //   Ascending for even blocks, descending for odd blocks.
                        3'd3: begin
                            // For 8 total, let's assume we want all ascending:
                            if (d[0] > d[4]) begin
                                d[0] <= d[4];
                                d[4] <= d[0];
                            end
                            if (d[1] > d[5]) begin
                                d[1] <= d[5];
                                d[5] <= d[1];
                            end
                            if (d[2] > d[6]) begin
                                d[2] <= d[6];
                                d[6] <= d[2];
                            end
                            if (d[3] > d[7]) begin
                                d[3] <= d[7];
                                d[7] <= d[3];
                            end
                            step <= step + 1'b1;
                        end

                        // Step 4:
                        //   (0,2), (1,3), (4,6), (5,7)
                        3'd4: begin
                            if (d[0] > d[2]) begin
                                d[0] <= d[2];
                                d[2] <= d[0];
                            end
                            if (d[1] > d[3]) begin
                                d[1] <= d[3];
                                d[3] <= d[1];
                            end
                            if (d[4] > d[6]) begin
                                d[4] <= d[6];
                                d[6] <= d[4];
                            end
                            if (d[5] > d[7]) begin
                                d[5] <= d[7];
                                d[7] <= d[5];
                            end
                            step <= step + 1'b1;
                        end

                        // Step 5:
                        //   (0,1), (2,3), (4,5), (6,7)
                        3'd5: begin
                            if (d[0] > d[1]) begin
                                d[0] <= d[1];
                                d[1] <= d[0];
                            end
                            if (d[2] > d[3]) begin
                                d[2] <= d[3];
                                d[3] <= d[2];
                            end
                            if (d[4] > d[5]) begin
                                d[4] <= d[5];
                                d[5] <= d[4];
                            end
                            if (d[6] > d[7]) begin
                                d[6] <= d[7];
                                d[7] <= d[6];
                            end
                            step  <= 3'd0;    // reset step
                            state <= DONE;    // sorting complete
                        end

                        // Default
                        default: begin
                            step  <= 3'd0;
                            state <= DONE;
                        end
                    endcase
                end

                //////////////////////////////////////////////////////////////////
                // DONE: Latch the sorted data to 'out_data', assert done = 1.
                //       Then go to START.
                //////////////////////////////////////////////////////////////////
                DONE: begin
                    // Write final sorted data out_data
                    for (i = 0; i < 8; i = i + 1) begin
                        out_data[i*WIDTH +: WIDTH] <= d[i];
                    end

                    done   <= 1'b1;
                    state  <= START;
                end

                //////////////////////////////////////////////////////////////////
                // DEFAULT
                //////////////////////////////////////////////////////////////////
                default: begin
                    state <= START;
                end
            endcase
        end
    end

endmodule