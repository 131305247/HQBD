module SetBitStreamCalculator #(
    parameter p_max_set_bit_count_width = 8  // Maximum bit-width of the set bit counter
)(
    input  wire                   i_clk,             // Clock signal
    input  wire                   i_rst_n,           // Active-low asynchronous reset
    input  wire                   i_ready,           // Ready signal to enable counting
    input  wire                   i_bit_in,          // Input bit stream
    output reg  [p_max_set_bit_count_width-1:0] o_set_bit_count // Set bit count output
);
    `ifdef BUG_1
        localparam MAX_COUNT = (1 << p_max_set_bit_count_width);
    `else
        localparam MAX_COUNT = (1 << p_max_set_bit_count_width) - 1;
    `endif
    reg i_ready_prev; 

    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            `ifdef BUG_0
                o_set_bit_count <= 1;
                i_ready_prev    <= 1;
            `else
                o_set_bit_count <= 0;
                i_ready_prev    <= 0; 
            `endif

        end else begin
            i_ready_prev <= i_ready; 
            `ifdef BUG_2
                if (i_ready) begin
                    o_set_bit_count <= 0;
                end else if (i_ready && i_bit_in && (o_set_bit_count < MAX_COUNT)) begin
                    o_set_bit_count <= o_set_bit_count + 1;
                end
            `elsif BUG_3
                if (!i_ready_prev) begin
                    o_set_bit_count <= 0;
                end else if (i_ready && i_bit_in && (o_set_bit_count < MAX_COUNT)) begin
                    o_set_bit_count <= o_set_bit_count + 1;
                end
            `elsif BUG_4
                if (i_ready && !i_ready_prev) begin
                    o_set_bit_count <= 0;
                end else if (i_ready && (o_set_bit_count < MAX_COUNT)) begin
                    o_set_bit_count <= o_set_bit_count + 1;
                end
            `else
                if (i_ready && !i_ready_prev) begin
                    o_set_bit_count <= 0;
                end else if (i_ready && i_bit_in && (o_set_bit_count < MAX_COUNT)) begin
                    o_set_bit_count <= o_set_bit_count + 1;
                end
            `endif
        end
    end

endmodule
