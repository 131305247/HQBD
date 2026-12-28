Complete the given partial Systemverilog code for an 8b10b decoder that supports control symbols only. The decoder should take a 10-bit input and produce an 8-bit output. It should handle edge cases like invalid control symbols. Provide the RTL code for the `decoder_8b10b` module with decoding logic.

#### Design Specification:
An 8b10b decoder is a digital circuit that converts a 10-bit Encoded codeword into an 8-bit word. The decoder should support the control symbols, and special codes used for synchronization and control purposes.

| **10-bit Input**      | **8-bit Output** | **Symbol** | **DEC Value** | **HEX Value** |
|-----------------------|------------------|------------|---------------|---------------|
| 001111 0100           | 000 11100        | K.28.0     | 28            | 1C            |
| 110000 1011           | 000 11100        | K.28.0     | 28            | 1C            |
| 001111 1001           | 001 11100        | K.28.1     | 60            | 3C            |
| 110000 0110           | 001 11100        | K.28.1     | 60            | 3C            |
| 001111 0101           | 010 11100        | K.28.2     | 92            | 5C            |
| 110000 1010           | 010 11100        | K.28.2     | 92            | 5C            |
| 001111 0011           | 011 11100        | K.28.3     | 124           | 7C            |
| 110000 1100           | 011 11100        | K.28.3     | 124           | 7C            |
| 001111 0010           | 100 11100        | K.28.4     | 156           | 9C            |
| 110000 1101           | 100 11100        | K.28.4     | 156           | 9C            |
| 001111 1010           | 101 11100        | K.28.5     | 188           | BC            |
| 110000 0101           | 101 11100        | K.28.5     | 188           | BC            |
| 001111 0110           | 110 11100        | K.28.6     | 220           | DC            |
| 110000 1001           | 110 11100        | K.28.6     | 220           | DC            |
| 001111 1000           | 111 11100        | K.28.7     | 252           | FC            |
| 110000 0111           | 111 11100        | K.28.7     | 252           | FC            |
| 111010 1000           | 111 10111        | K.23.7     | 247           | F7            |
| 000101 0111           | 111 10111        | K.23.7     | 247           | F7            |
| 110110 1000           | 111 11011        | K.27.7     | 251           | FB            |
| 001001 0111           | 111 11011        | K.27.7     | 251           | FB            |
| 101110 1000           | 111 11101        | K.29.7     | 253           | FD            |
| 010001 0111           | 111 11101        | K.29.7     | 253           | FD            |
| 011110 1000           | 111 11110        | K.30.7     | 254           | FE            |
| 100001 0111           | 111 11110        | K.30.7     | 254           | FE            |

#### Latency: Output Latency is 1 clock cycle.

#### Edge Cases:
- **Invalid Control Symbol**: The decoder should detect and handle invalid control symbols by setting output to 0.

#### Example Operations:

**Example 1: Decoding a Control Symbol**

- **Input**: `decoder_in = 10'b0011110100`
- **Expected Output**: `decoder_out = 8'h1C`, `control_out = 1'b1`
- **Input**: `decoder_in = 10'b1100001011`
- **Expected Output**: `decoder_out = 8'h1C`, `control_out = 1'b1`

**Example 2: Decoding an Invalid Control Symbol**

- **Input**: `decoder_in = 10'b1111111111`
- **Expected Output**: `decoder_out = 8'b00000000`, `control_out = 1'b0`

```verilog
module decoder_8b10b (
    input  logic        clk_in,       // trigger on rising edge
    input  logic        reset_in,     // reset_in, assert HI
    input  logic [9:0]  decoder_in,   // 10bit input
    output logic [7:0]  decoder_out,  // 8bit decoded output
    output logic        control_out   // control char, assert HI for control words
);

logic [9:0] s_in_10b_reg;  
logic [7:0] s_decoder_out; 
logic s_control_out;     

always_ff @(posedge clk_in or posedge reset_in) begin
    if (reset_in) begin
        s_in_10b_reg <= 10'b0000000000;
        s_decoder_out <= 8'b00000000;
        s_control_out <= 1'b0;
    end else begin
        s_in_10b_reg <= decoder_in;
        s_decoder_out <= 8'b00000000;
        s_control_out <= 1'b0;

        // Insert code here to decode the incoming 10-bit code with the valid control symbols
       
endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
