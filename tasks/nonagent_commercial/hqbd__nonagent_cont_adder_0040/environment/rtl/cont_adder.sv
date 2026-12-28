`timescale 1ns/1ps

module continuous_adder (
    input logic         clk,         // Clock signal
    input logic         reset,       // Reset signal, Active high and Synchronous
    input logic [7:0]   data_in,     // Input data stream (8-bit)
    input logic         data_valid,  // Input data valid signal
    output logic [7:0]  sum_out,     // Output the accumulated sum
    output logic        sum_ready    // Signal to indicate sum is output and accumulator is reset
);

    logic [7:0] sum_accum;

    always_ff @(posedge clk) begin
        if (reset) begin
            sum_accum         <= 8'd0;
            sum_ready         <= 1'b0;
            sum_out           <= 8'h0;
        end
        else begin
            if (data_valid) begin
                sum_accum     <= sum_accum + data_in;

                if (sum_accum + data_in >= 8'd100) begin
                    sum_out   <= sum_accum + data_in;
                    sum_ready <= 1'b1;
                    sum_accum <= 8'd0;
                end
                else begin
                    sum_ready <= 1'b0;
                end
            end
        end
    end

endmodule