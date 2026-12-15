module binary_to_one_hot_decoder_sequential #(
    parameter BINARY_WIDTH = 5,  // Width of binary input
    parameter OUTPUT_WIDTH = 32 // Width of one-hot output
)(
    input  wire                   i_clk,          // Clock signal
    input  wire                   i_rstb,         // Asynchronous reset, active low
    input  wire [BINARY_WIDTH-1:0] i_binary_in,    // Binary input
    output reg  [OUTPUT_WIDTH-1:0] o_one_hot_out   // One-hot encoded output
);

    // Internal signal to store the next one-hot value
    reg [OUTPUT_WIDTH-1:0] one_hot_next;

    // Asynchronous reset logic or one-hot decoding logic
    always @(posedge i_clk or negedge i_rstb) begin
        if (!i_rstb) begin
            `ifdef BUG_0
                // Asynchronous reset: set output to all zeros
                o_one_hot_out <= {OUTPUT_WIDTH{1'b1}};
            `else   
                o_one_hot_out <= {OUTPUT_WIDTH{1'b0}};
            `endif
        end else begin
            // On the rising edge of the clock, update the one-hot output
            o_one_hot_out <= one_hot_next;
        end
    end

    // Generate the next one-hot value combinationally
    always @(*) begin
        // Default: all zeros
        `ifdef BUG_1
            one_hot_next = {OUTPUT_WIDTH{1'b1}};
            // Check if i_binary_in is within valid range
            if (i_binary_in < OUTPUT_WIDTH) begin
                // Set the corresponding bit based on i_binary_in
                one_hot_next[i_binary_in] = 1'b1;
            end
        `elsif BUG_2
            one_hot_next = {OUTPUT_WIDTH{1'b0}};
            // Check if i_binary_in is within valid range
            if (i_binary_in < OUTPUT_WIDTH) begin
                // Set the corresponding bit based on i_binary_in
                one_hot_next[i_binary_in] = 1'b0;
            end
        `else
            one_hot_next = {OUTPUT_WIDTH{1'b0}};
            // Check if i_binary_in is within valid range
            if (i_binary_in < OUTPUT_WIDTH) begin
                // Set the corresponding bit based on i_binary_in
                one_hot_next[i_binary_in] = 1'b1;
            end
        `endif
    end

endmodule
