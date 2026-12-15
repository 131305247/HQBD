Complete the given partial Systemverilog code for an 64b66b decoder that supports decoding a 66-bit input word into a 64-bit data output and extracts the 2-bit sync header for validation. The decoder should identify if the sync header corresponds to valid data encoding or unsupported control encoding. It should only handle data decoding (when the sync header is `2'b01`) and set the output to `0` for unsupported sync headers. The design should handle the input and output with a latency of one clock cycle.

#### **Design Specifications**:
The decoder processes a 66-bit input word (`decoder_data_in`) and extracts:
1. A **2-bit sync header** (`sync_header_in`), which indicates the encoding type:
   - `2'b01`: Indicates valid data encoding.
   - `2'b10`: Indicates control encoding, which is unsupported.
2. A **64-bit data word** (`data_in`), which is decoded when the sync header is valid.

#### **Behavior**:
- **Valid Sync Header (`2'b01`)**:
  - Extract the 64-bit data and pass it to the output.
- **Unsupported Sync Header (`2'b10`)**:
  - Output all zeros (`64'b0`).
- **Invalid Sync Headers**:
  - For any other sync header (e.g., `2'b00`, `2'b11`), output all zeros (`64'b0`).

#### **Edge Cases**:
- **Unsupported or Invalid Sync Header**: 1-bit `sync_error` output flag indicating invalid or unsupported sync headers. HIGH when sync header received is either `2'b00` , `2'b11` or `2'b10`.

#### **Example Operations**:

**Example 1**: Decoding Valid Data
- **Input**: `decoder_data_in = {2'b01, 64'hA5A5A5A5A5A5A5A5}`
- **Expected Output**: `decoder_data_out = 64'hA5A5A5A5A5A5A5A5`, `sync_error = 0`

**Example 2**: Decoding Unsupported Control
- **Input**: `decoder_data_in = {2'b10, 64'hFFFFFFFFFFFFFFFF}`
- **Expected Output**: `decoder_data_out = 64'h0000000000000000`, `sync_error = 1`

**Example 3**: Invalid Sync Header
- **Input**: `decoder_data_in = {2'b11, 64'hFFFFFFFFFFFFFFFF}`
- **Expected Output**: `decoder_data_out = 64'h0000000000000000`, `sync_error = 1`

```verilog
module decoder_64b66b (
    input  logic         clk_in,              // Clock signal
    input  logic         rst_in,              // Asynchronous reset (active high)
    input  logic [65:0]  decoder_data_in,     // 66-bit encoded input
    output logic [63:0]  decoder_data_out,    // Decoded 64-bit data output
    output logic         sync_error           // Sync error flag
);

    logic [1:0] sync_header; 
    logic [63:0] data_in;    

    
    assign sync_header = decoder_data_in[65:64];
    assign data_in = decoder_data_in[63:0];

    always_ff @(posedge clk_in or posedge rst_in) begin
        if (rst_in) begin
            decoder_data_out <= 64'b0; 
            sync_error <= 1'b0;        
        end 
        else begin
            
        // Insert code here to decode the incoming 66-bit Data words

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
