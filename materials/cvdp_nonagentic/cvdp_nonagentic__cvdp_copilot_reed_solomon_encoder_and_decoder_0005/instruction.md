Complete the given partial SystemVerilog RTL code for the reed_solomon_encoder module. The `reed_solomon_encoder` module implements a Reed-Solomon error correction encoder in SystemVerilog. It is designed to generate a codeword by encoding input data symbols along with parity symbols, which are used for error detection and correction in communication systems. The module has three primary parameters: `DATA_WIDTH`, which defines the width of the input data symbols (default is 8 bits), `N`, the total number of symbols in the codeword (default is 255), and `K`, the number of data symbols (default is 223). The number of parity symbols is derived from the difference between `N` and `K`. The function `generator_polynomial` is responsible for providing the necessary polynomial coefficients for this calculation, and the feedback is XORed with the previous parity value to generate the new parity symbols. These parity values are stored and used to generate the complete codeword.

The module has several input and output signals. The inputs include `clk` (the clock signal), `reset` (active-high reset to initialize the module), `enable` (active high control signal to begin encoding), `data_in` (the input data symbol to be encoded), and `valid_in` (active high signal indicating whether the input data is valid). The outputs are `codeword_out` (the encoded output, which includes both the data symbols and the parity symbols), `valid_out` (active high signal indicating whether the output codeword is valid), and `parity_0` and `parity_1` (the two parity symbols of the codeword).

The module operates synchronously with the clock, and its internal state is reset when the reset signal is asserted. When `enable` is high and `valid_in` is asserted, the module processes the input data symbol and computes the parity symbols, updating the output codeword and valid signals. The reset logic ensures that all internal registers are cleared when the reset signal is active, while the module continues encoding as long as `enable` is high and valid data is provided.

``` verilog

module reed_solomon_encoder #(
    parameter DATA_WIDTH = 8,   // Width of input data symbols
    parameter N = 255,         // Total number of symbols in the codeword
    parameter K = 223          // Number of data symbols
) (
    input wire clk,
    input wire reset,
    input wire enable,
    input wire [DATA_WIDTH-1:0] data_in,
    input wire valid_in,
    output reg [DATA_WIDTH-1:0] codeword_out,
    output reg valid_out,
    output reg [DATA_WIDTH-1:0] parity_0,
    output reg [DATA_WIDTH-1:0] parity_1
);

    localparam PARITY_SYMBOLS = N - K;// Number of parity symbols 

    // Internal registers for shift-register based encoding
    reg [DATA_WIDTH-1:0] feedback;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            // Reset all registers
            parity_0 <= 0 ;
            parity_1 <= 0 ;
            codeword_out <= 0;
            valid_out <= 0;
        end else if (enable && valid_in) begin
              // Insert code here to compute parity_0 and parity_1 
        end
    end

    function [DATA_WIDTH-1:0] generator_polynomial;
       // Insert code here for  generator_polynomial to choose between 8'h1D and 8'h33 based on  index
    endfunction

endmodule



```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
