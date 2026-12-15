module fixed_priority_arbiter(
    input clk,                    // Clock signal
    input reset,                  // Active high reset signal
    input enable,                 // Enable signal for the arbiter
    input clear,                  // Clear signal to manually clear the grant
    input [7:0] req,              // 8-bit request signal; each bit represents a request from a different source
    output reg [7:0] grant,       // 8-bit grant signal; only one bit will be set high based on priority
    output reg [2:0] active_grant // Binary encoded grant index
);
    reg locked;                   // Lock signal to hold the grant

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset all signals
            grant <= 8'b00000000;
            locked <= 1'b0;
            active_grant <= 3'b000;
        end else if (!enable) begin
            // Disable arbiter operation, clear grant
            grant <= 8'b00000000;
            locked <= 1'b0;
            active_grant <= 3'b000;
        end else if (clear) begin
            grant <= 8'b00000000;
            active_grant <= 3'b000;
            locked <= 1'b0;
        end else begin
            if (locked) begin
                if (req[active_grant]) begin
                    grant <= (8'b00000001 << active_grant);
                end else begin
                    grant <= 8'b00000000;
                    locked <= 1'b0;
                end
            end else begin
                if (req[0]) begin
                    grant <= 8'b00000001;
                    locked <= 1'b1;
                    active_grant <= 3'b000;
                end else if (req[1]) begin
                    grant <= 8'b00000010;
                    locked <= 1'b1;
                    active_grant <= 3'b001;
                end else if (req[2]) begin
                    grant <= 8'b00000100;
                    locked <= 1'b1;
                    active_grant <= 3'b010;
                end else if (req[3]) begin
                    grant <= 8'b00001000;
                    locked <= 1'b1;
                    active_grant <= 3'b011;
                end else if (req[4]) begin
                    grant <= 8'b00010000;
                    locked <= 1'b1;
                    active_grant <= 3'b100;
                end else if (req[5]) begin
                    grant <= 8'b00100000;
                    locked <= 1'b1;
                    active_grant <= 3'b101;
                end else if (req[6]) begin
                    grant <= 8'b01000000;
                    locked <= 1'b1;
                    active_grant <= 3'b110;
                end else if (req[7]) begin
                    grant <= 8'b10000000;
                    locked <= 1'b1;
                    active_grant <= 3'b111;
                end else begin
                    // No requests active
                    grant <= 8'b00000000;
                end
            end
        end
    end
endmodule