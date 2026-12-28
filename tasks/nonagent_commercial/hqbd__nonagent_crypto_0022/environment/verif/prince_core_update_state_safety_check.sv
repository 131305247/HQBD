module prince_core_update_state_safety_check (
    input wire           clk,
    input wire           reset_n,
    input wire           encdec,
    input wire           next,
    output wire          ready,
    input wire [127 : 0] key,
    input wire [63 : 0]  block,
    output wire [63 : 0] result
);

    prince_core dut (
        .clk(clk),
        .reset_n(reset_n),
        .encdec(encdec),
        .next(next),
        .ready(ready),
        .key(key),
        .block(block),
        .result(result)
    );

endmodule : prince_core_update_state_safety_check