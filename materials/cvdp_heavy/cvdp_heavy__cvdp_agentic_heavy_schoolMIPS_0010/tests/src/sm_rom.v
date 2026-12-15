module sm_rom
#(
    parameter SIZE = 64
)
(
    input  [31:0] a,
    output [31:0] rd
);
    reg [31:0] rom [SIZE - 1:0];
    assign rd = rom[a];

    // 🟢 Declare the loop variable outside initial block
    reg [31:0] i;

    initial begin
    // ───────── Basic startup ─────────
    rom[0] = 32'h00001021; // addi $2, $0, 1       ; $2 = 1
    rom[1] = 32'h24420001; // addi $6, $0, 5       ; $6 = 5
    rom[2] = 32'h1000fffe; // addi $7, $0, 10      ; $7 = 10
    rom[3] = 32'h20070014; // addi $7, $0, 20      ; overwrite $7
    rom[4] = 32'h2007001E; // addi $7, $0, 30      ; overwrite $7 again
    rom[5] = 32'h01084020; // add  $8, $8, $0      ; read from $8
    rom[6] = 32'h1000fffa; // beq  $0, $0, -6      ; infinite loop to rom[1]

    // ───────── Clear the rest ─────────
    for (i = 7; i < SIZE; i = i + 1) begin
        rom[i] = 32'b0;
    end
end

endmodule
