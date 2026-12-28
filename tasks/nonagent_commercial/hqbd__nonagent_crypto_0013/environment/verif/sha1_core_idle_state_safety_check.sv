module sha1_core_idle_state_safety_check (
    input wire            clk,
    input wire            reset_n,
    input wire            init,
    input wire            next,
    input wire [511 : 0]  block,
    output wire           ready,
    output wire [159 : 0] digest,
    output wire           digest_valid
);

    sha1_core dut (
        .clk(clk),
        .reset_n(reset_n),
        .init(init),
        .next(next),
        .block(block),
        .ready(ready),
        .digest(digest),
        .digest_valid(digest_valid)
    );

endmodule : sha1_core_idle_state_safety_check