`timescale 1ns/1ps
module swizzler #(
    parameter int N = 8,
    parameter [N*$clog2(N)-1:0] MAPPING = {
        3'd7, 3'd5, 3'd6, 3'd4, 3'd3, 3'd1, 3'd2, 3'd0
    }
)(
    input  logic [N-1:0] data_in,
    output logic [N-1:0] data_out
);
    localparam int M = $clog2(N);
    logic [M-1:0] map_idx [N-1:0];

    genvar j;
    generate
        for (j = 0; j < N; j++) begin : lane_mapping
            assign map_idx[j] = MAPPING[j*M +: M];
        end
    endgenerate

    always_comb begin
        for (int i = 0; i < N; i++) begin : lane_mapping
            if (map_idx[i] >=0 && map_idx[i] < N) begin
                data_out[i] = data_in[map_idx[i]];
            end else begin
                data_out[i] = 1'b0;
            end
        end
    end

endmodule