module cascaded_encoder #(
    parameter N = 32,       // Total number of inputs (should be a power of 2)
    parameter M = 5         // Output width (log2(N) = 5 for 32 inputs)
)(
    input  [N-1:0] input_signal,      // Input vector (N bits wide)
    output reg [M-1:0] out,           // Output vector (M bits wide)
    output [M-2:0] out_upper_half,    // Output of the upper half encoder
    output [M-2:0] out_lower_half     // Output of the lower half encoder
);

    // Internal wires to hold the outputs of the left and right encoders
    wire [M-2:0] out_left, out_right;  // M-2 width for the left and right submodules' outputs
    wire enable_left, enable_right;

    // Number of inputs handled by each submodule (half of N)
    localparam L = N / 2;  // Size of each submodule the cascade

    // First priority encoder for the top half of the inputs (left side)
    priority_encoder #(
        .N(L),            // Number of inputs the left encoder (L = N/2)
        .M(M-1)           // Output width for submodule (M-1)
    ) left_encoder (
        .input_signal(input_signal[N-1:L]),   // Top half of the inputs (from bit N-1 to L)
        .out(out_left)     // Output of the left encoder
    );

        // Second priority encoder for the bottom half of the inputs (right side)
    priority_encoder #(
        .N(L),            // Number of inputs input_signal the right encoder (L = N/2)
        .M(M-1)           // Output width for submodule (M-1)
    ) right_encoder (
        .input_signal(input_signal[L-1:0]),   // Bottom half of the inputs (from bit L-1 to 0)
        .out(out_right)    // Output of the right encoder
    );


    // Enable signals to determine if there's an active input input_signal each half
    assign enable_left = |input_signal[N-1:L];  // Left encoder enabled if any active bit input_signal the left half
    assign enable_right = |input_signal[L-1:0]; // Right encoder enabled if any active bit input_signal the right half

    // Combine the results from both submodules (left and right)
    always @(*) begin
        `ifndef BUG_0
            if (enable_left) begin
                out = {1'b1, out_left};  // Left encoder has active input, MSB is 1
            end else if (enable_right) begin
                out = {1'b0, out_right}; // Right encoder has active input, MSB is 0                
            `else
            if (enable_left) begin
                out = {1'b0, out_left};  // Left encoder has active input, MSB is 1
            end else if (enable_right) begin
                out = {1'b1, out_right}; // Right encoder has active input, MSB is 0 
            `endif
        end else begin
            `ifndef BUG_1
                out = {M{1'b0}};  // No active input
            `else  
                out = {M{1'b1}};  // No active input
            `endif
        end
    end

    // Assign the outputs of the left and right encoders 
    assign out_upper_half = out_left;  // Upper half encoder output
    assign out_lower_half = out_right; // Lower half encoder output

endmodule

module priority_encoder #(
    parameter N = 8,          
    parameter M = 3          
)(
    input  [N-1:0] input_signal,        
    output reg [M-1:0] out     
);

integer i; 
reg found; // Flag to indicate if we have found the first active bit

always @(*) begin
    out = {M{1'b0}};  
    found = 0;        
      `ifndef BUG_2
    for (i = N-1; i >= 0; i = i - 1) begin
        if (input_signal[i] && !found) begin  // Check if this bit is active and no bit has been found yet
            out = i[M-1:0];  // Set the output to the index of the first active bit
            found = 1;        // Set the flag to prevent overwriting the output
        end
    end
    `else 
    for (i = M; i >= 0; i = i - 1) begin
        if (input_signal[i] && !found) begin  // Check if this bit is active and no bit has been found yet
            out = i[M-1:0];  // Set the output to the index of the first active bit
            found = 1;        // Set the flag to prevent overwriting the output
        end
    end
    `endif
end

endmodule
