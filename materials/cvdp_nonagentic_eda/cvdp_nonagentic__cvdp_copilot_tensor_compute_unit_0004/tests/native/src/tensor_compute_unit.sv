module tensor_compute_unit #(
    parameter SIZE = 3,
    parameter INPUT_DATA_WIDTH  = 8,             // Bit-width of input data
    parameter OUTPUT_DATA_WIDTH = (INPUT_DATA_WIDTH * 2) + $clog2(SIZE)    // Bit-width of output data
)(
    input clk,
    input reset,
    input enable, // Enable signal for different operation
    input  logic [SIZE*SIZE*INPUT_DATA_WIDTH-1:0] input_tensor1, // Input tensor 1 (flat buffer)
    input  logic [SIZE*SIZE*INPUT_DATA_WIDTH-1:0] input_tensor2, // Input tensor 2 (flat buffer)
    output logic [SIZE*SIZE*OUTPUT_DATA_WIDTH-1:0] output_tensor, // Computed output tensor
    input  logic [INPUT_DATA_WIDTH-1:0]  scalar,      // Scalar value
    input  logic [1:0]   op_type,     // Operation type: 00=Matrix Mul, 01=Elementwise Add, 10=Elementwise Multiplication, 11=Scalar addition
    output logic done
);

    // PE Array instantiation
    systolic_array #(.SIZE(SIZE), .INPUT_DATA_WIDTH(INPUT_DATA_WIDTH), .OUTPUT_DATA_WIDTH(OUTPUT_DATA_WIDTH))
        pe_array_inst (
            .clk(clk),
            .reset(reset),
            .input_tensor1(input_tensor1),
            .input_tensor2(input_tensor2),
            .output_tensor(output_tensor),
            .op_type(op_type),
            .scalar(scalar),
            .enable(enable),
            .done(done)
    );

endmodule

module processing_element #(
    parameter SIZE = 3,
    parameter INPUT_DATA_WIDTH  = 8,             // Bit-width of input data
    parameter OUTPUT_DATA_WIDTH = (INPUT_DATA_WIDTH * 2) + $clog2(SIZE)    // Bit-width of output data
) (
    input clk,
    input reset,
    input  logic [INPUT_DATA_WIDTH-1:0]  a_input,     // Row input tensor
    input  logic [INPUT_DATA_WIDTH-1:0]  b_input,     // Column input tensor
    input  logic [INPUT_DATA_WIDTH-1:0]  scalar,      // Scalar value
    input  logic [1:0]   op_type,     // Operation type: 00=Matrix Mul, 01=Elementwise Add, 10=Elementwise Multiplication, 11=Scalar addition
    input                enable,      // Enable signal for MAC operation
    output logic [OUTPUT_DATA_WIDTH-1:0]  result       // Result output
);

    reg [OUTPUT_DATA_WIDTH-1:0] acc;                  // Accumulator for MAC operation

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            acc    <= 0;
        end
        else begin
            if (enable) begin
                case (op_type)
                    `ifndef BUG_0

                    2'b00: acc <= acc + (a_input * b_input); // MAC for matrix multiplication
                    `else 
                    2'b00: acc <= acc - (a_input * b_input); // MAC for matrix multiplication

                    `endif

                    `ifndef BUG_1
                        2'b01: acc <= a_input + b_input;     // Elementwise addition
                    `else 
                        2'b01: acc <= a_input - b_input;     // Elementwise addition
                    `endif
                    `ifndef BUG_2

                    2'b10: acc <= a_input * b_input;     // Elementwise multiplication
                    `else 
                    2'b10: acc <= a_input + b_input;     // Elementwise multiplication

                    `endif

                    `ifndef BUG_3

                    2'b11: acc <= a_input + scalar;      // Scalar-tensor addition
                    `else 
                    2'b11: acc <= a_input - scalar;      // Scalar-tensor addition

                    `endif

                endcase
            end else begin
                acc <= 0;
            end
        end
    end

    assign result = acc; 

endmodule



module systolic_array #(
    parameter SIZE = 3,
    parameter INPUT_DATA_WIDTH  = 8,             // Bit-width of input data
    parameter OUTPUT_DATA_WIDTH = (INPUT_DATA_WIDTH * 2) + $clog2(SIZE)    // Bit-width of output data
)(
    input clk,
    input reset,
    input enable,
    input  logic  [SIZE*SIZE*INPUT_DATA_WIDTH-1:0] input_tensor1, 
    input  logic  [SIZE*SIZE*INPUT_DATA_WIDTH-1:0] input_tensor2, 
    input  logic  [INPUT_DATA_WIDTH-1:0] scalar,
    input  logic  [1:0]              op_type,
    output logic  [SIZE*SIZE*OUTPUT_DATA_WIDTH-1:0] output_tensor,
    output logic done
);

    // FSM states
    typedef enum logic {
        IDLE = 1'b0,
        IN_OPERATION = 1'b1
    } state_t;

    state_t current_state;

    // Registers for operation management
    logic [SIZE*SIZE*INPUT_DATA_WIDTH-1:0] tensor1;       // copy of input1
    logic [SIZE*SIZE*INPUT_DATA_WIDTH-1:0] tensor2;       // copy of input2
    logic [SIZE*INPUT_DATA_WIDTH-1:0] row_input;
    logic [SIZE*INPUT_DATA_WIDTH-1:0]  col_input;
    logic [SIZE*SIZE*OUTPUT_DATA_WIDTH-1:0] pe_result;
    logic [1:0] op;   
    logic [SIZE*SIZE*OUTPUT_DATA_WIDTH-1:0] intermediate_result; // only used for elementwise operations


    logic computation_done;
    int   count       = 0;
    int count_delay = 0;
    logic en_pe;
    int i,j;  

    // FSM: Next State Logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            current_state    <= IDLE;
            count            <= 0;
            computation_done <= 0;
            done <= 0;
            for (j = 0; j < SIZE*SIZE; j = j + 1) begin
                output_tensor[j*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH] <= 0; 
                intermediate_result[j*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH] <= 0;
            end  
        end else begin
            case (current_state)
                IDLE: begin        // if enable, then start the computataion 
                    done <= 0;     // Reset the done back to 0 (pulse of one clock cycle)
                    count <= 0;
                    count_delay <= 0;
                    if (enable) begin
                        for (i = 0; i < SIZE*SIZE; i = i + 1) begin
                            tensor1[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= input_tensor1[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH];
                            tensor2[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= input_tensor2[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH];
                            output_tensor[j*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH] <= 0; 
                            intermediate_result[j*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH] <= 0;
                        end
                        op <= op_type;
                        current_state <= IN_OPERATION;

                    end else
                        current_state <= IDLE;
                end
            
                // Update the intermediate result for elementwise operation if all elements have not processed
                // Store the final result when computation_done is set
                IN_OPERATION: begin  
                    if (computation_done) begin
                        for (i = 0; i < SIZE; i = i + 1) begin
                            for (j = 0; j < SIZE; j = j + 1) begin
                                output_tensor[(i*SIZE + j)*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH] <= intermediate_result[(i*SIZE + j)*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH];
                            end
                        end
                        computation_done <= 0; // Set the computation_done to  0
                        current_state <= IDLE;    // Return to idle after collecting results
                        done <= 1;
                                     
                    end else begin 
                        // Collect the result in a intermediate signal in a specific format based on operation type
                        for (i = 0; i < SIZE; i = i + 1) begin
                            for (j = 0; j < SIZE; j = j + 1) begin
                                if (op == 2'b00) begin   // Matrix Multiplication
                                   intermediate_result[(i*SIZE + j)*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH] <= pe_result[(i*SIZE + j)*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH];
                                end
                                else if (op == 2'b01 || op == 2'b10 || op == 2'b11) begin //Elementwise operations              
                                    if (i==j) begin
                                        intermediate_result[(i*SIZE + (count_delay-1))*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH] <= pe_result[(i*SIZE + j)*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH];                               
                                    end
                                end
                                else begin
                                        intermediate_result[(i*SIZE + j)*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH] <= 0;
                                end
                            end
                        end
                        current_state <= IN_OPERATION;
                    end
                end

            endcase
        end
    end  

    // Provide input to the PE Array as  separate Row and Col input and signal if computation is completed
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < SIZE; i = i + 1) begin
                row_input[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= 0; 
            end
            for (j = 0; j < SIZE; j = j + 1) begin
                col_input[j*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= 0; 
            end   
        end
        // During IN_OPERATION state, Insert each element from the input tensor into each Processing element
        else begin
            if ((current_state == IN_OPERATION) & (count_delay < SIZE) & (!(computation_done))) begin
                case (op)
                    2'b00: begin // Matrix Multiplication
                        // Matrix Multiplication
                        if (count < SIZE) begin
                            for (i = 0; i < SIZE; i = i + 1) begin
                                row_input[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= tensor1[(i*SIZE+count)*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH];  
                                col_input[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= tensor2[(i+SIZE*count)*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH]; 
                            end
                            en_pe <= 1;
                            count <= count + 1;
                        end else begin
                            for (i = 0; i < SIZE; i = i + 1) begin
                                row_input[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= 0;
                                col_input[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= 0;
                            end
                            count <= 0;
                        end 
                    end

                    2'b01, 2'b10, 2'b11: begin // Elementwise Add/ROWultiply
                        if (count < SIZE) begin
                            for (i = 0; i < SIZE; i = i + 1) begin
                                row_input[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= tensor1[(i*SIZE + count)*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH]; 
                                col_input[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= tensor2[(i*SIZE + count)*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH]; 
                            end
                            en_pe <= 1;
                            count <= count + 1;
                           
                        end else begin
                            for (i = 0; i < SIZE; i = i + 1) begin
                                row_input[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= 0;
                                col_input[i*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH] <= 0;
                            end
                            count <= 0;
                        end 
                    end
                endcase
            end else begin
                if (count_delay == SIZE) begin
                    computation_done <= 1;
                    en_pe <= 0;
                end
            end

            count_delay <= count;  

        end 
    end

    // Instantiate PEs in a grid of SIZE x SIZE 
    genvar gi, gj;
    
    generate
        for (gi = 0; gi < SIZE; gi = gi + 1) begin : PE_ROW
            for (gj = 0; gj < SIZE; gj = gj + 1) begin : PE_COL
                
                processing_element #(.SIZE(SIZE), .INPUT_DATA_WIDTH(INPUT_DATA_WIDTH), .OUTPUT_DATA_WIDTH(OUTPUT_DATA_WIDTH))
                pe_inst (
                    .clk(clk),
                    .reset(reset),
                    .a_input(row_input[gi*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH]),
                    .b_input(col_input[gj*INPUT_DATA_WIDTH +: INPUT_DATA_WIDTH]),
                    .op_type(op),
                    .enable(en_pe),
                    .scalar(scalar),
                    .result(pe_result[(gi*SIZE + gj)*OUTPUT_DATA_WIDTH +: OUTPUT_DATA_WIDTH])
                );
            end
        end
    endgenerate

endmodule
