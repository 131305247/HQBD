module signal_correlator (
    input clk,
    input reset,
    input [7:0] input_signal,
    input [7:0] reference_signal,
    output reg [3:0] correlation_output
);

integer i;
reg [3:0] sum;

always @(posedge clk or posedge reset) begin
    if (reset) begin
        `ifndef BUG_0
        correlation_output <= 0;
        sum = 0;
        `else
        correlation_output <= 4'd15;
        sum = 4'd15;
        `endif
    end else begin
        sum = 0;

        for (i = 0; i < 8; i = i + 1) begin
            `ifndef BUG_1
            sum = sum + (input_signal[i] & reference_signal[i]);
            `else
            sum = sum + (input_signal[i] ^ reference_signal[i]);
            `endif
        end

        `ifndef BUG_2
        correlation_output <= sum;
        `else
        correlation_output <= sum + 1;
        `endif
    end
end

endmodule
