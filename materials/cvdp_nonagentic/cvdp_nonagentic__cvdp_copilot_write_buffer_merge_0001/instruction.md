Complete the provided partial SystemVerilog code named `write_buffer_merge`, which implements a write buffer designed to merge multiple incoming writes into a larger, contiguous output. Below are the specifications for the incomplete parts of the module.

## Module Specifications

### Clock Synchronization
- The module operates on the **positive edge of the clock (`clk`)**. All sequential logic, including reset behavior, internal signal updates, and output generation, must be synchronized with the rising edge of `clk`.

### Reset Behavior
- The design uses a **synchronous active-high reset (`srst`)**. When reset is asserted high:
  1. All write requests (`wr_en_in`) will be ignored.
  2. If the design enters reset during an ongoing write request and the buffer is not yet full:
     - All merged data in the buffer (`merged_data`) and the write count (`write_count`) will be flushed.
     - The system must restart writes from the first location after coming out of reset.
  3. Inputs must only be provided when the design is not in reset to ensure accurate execution of write requests.
  4. All outputs (`wr_en_out`, `wr_addr_out`, `wr_data_out`) will be cleared to `0` during reset.

### Addressing Description
- Consider the following parameter example:
  - `INPUT_DATA_WIDTH = 16`: Each memory word is 16 bits wide.
  - `INPUT_ADDR_WIDTH = 8`: This gives `2^8 = 256` locations in the memory to write.
  - `BUFFER_DEPTH = 4`: The buffer can merge 4 words into one output word.

- **Memory Size at Input**:
  - The total memory size at the input is `256 x 16` (256 locations, each 16 bits wide).

- **Transformation at Output**:
  - At the output, since `BUFFER_DEPTH = 4`, the buffer merges 4 input words into one output word. This reduces the number of locations at the output to `256 / 4 = 64`.
  - The output memory still has the same size (`64 x 64`), but the addressing range changes.
  - To address the 64 locations at the output, we need only `log2(64) = 6` bits. Therefore, the output address (`wr_addr_out`) is derived by removing the least significant bits (LSBs) from the input address (`wr_addr_in`) corresponding to `$clog2(BUFFER_DEPTH)`. The remaining bits form the transformed output address.

- **Addressing Constraints**:
  - The user must ensure the following constraints for proper module operation:
    1. The first write address (`wr_addr_in`) must be aligned to the **boundary limits** for `BUFFER_DEPTH` words. For example, with `BUFFER_DEPTH = 4`, valid starting addresses must be multiples of 4 (e.g., 0, 4, 8, ...).
    2. After the first write, subsequent writes for the same `BUFFER_DEPTH` group must have addresses incremented by 1. This ensures sequential writes within the group.

### Base Address Logic
- Implement the logic for capturing the base address (`base_addr`) during the first write in the buffer:
  - Use the **most significant bits (MSBs)** of `wr_addr_in`, ignoring the LSBs determined by `$clog2(BUFFER_DEPTH)`. This transformation aligns with the output memory addressing described above.
  - Update `base_addr` only when the first write request is received otherwise, retain the value.

### Merged Data Logic
- Concatenation of incoming data (`wr_data_in`) into the `merged_data` buffer should follow the following logic:  
  - Each new write shifts the current data in `merged_data` to the right by `INPUT_DATA_WIDTH` bits, appending the new data to the most significant bits.
  - **Example:**  
    If `merged_data` holds `DATA1`, and `wr_data_in` provides `DATA2` on the next clock cycle, the updated `merged_data` should become `{DATA2, DATA1}`.

### Output Logic for BUFFER_DEPTH > 1
- Implement the logic to generate the outputs `wr_en_out`, `wr_addr_out`, and `wr_data_out`:
  - **Reset Behavior:** During a synchronous reset (`srst`), ensure all outputs are cleared (equal to 0).
  - **Trigger Condition:** Outputs should be updated when the buffer becomes full.
  - **Latency:** The outputs must be synchronized to the clock and reflect valid data **2 clock cycles** after the last buffer write is received.
  - **Output Behavior:**
    - `wr_en_out`: Set to 1 for one cycle, when outputs are valid, and defaults to `0` otherwise.
    - `wr_addr_out`: Set to the transformed `base_addr` when the buffer is full. Retains its value until the next valid output.
    - `wr_data_out`: Set to the concatenated `merged_data` when the buffer is full. Retains its value until the next valid output.

### Passthrough Logic for BUFFER_DEPTH = 1
- When `BUFFER_DEPTH = 1`, the module should operate in passthrough mode with the following characteristics:
  - **Reset Behavior:** During a synchronous reset, all outputs should be cleared (`0`).
  - **Output Latency:** Outputs must have a latency of **1 clock cycle**.  
    - For example, if input signals are provided in clock cycle 1, their corresponding outputs should become valid in clock cycle 2.
  - **Behavior:** Inputs should be forwarded directly to outputs after the 1-clock-cycle delay(including input address without any modification).

---

## Notes
1. Focus only on completing the sections mentioned above.
2. All other aspects, including reset behavior, write count, and base address logic, are already defined in the partial code.
3. Ensure the synthesizability and correctness of the module.

```
module write_buffer_merge #(
  parameter INPUT_DATA_WIDTH  = 32,                                     // Width of input data
  parameter INPUT_ADDR_WIDTH  = 16,                                     // Width of input address
  parameter BUFFER_DEPTH      = 8,                                      // Depth of the write buffer
  parameter OUTPUT_DATA_WIDTH = INPUT_DATA_WIDTH * BUFFER_DEPTH,        // Width of merged output data
  parameter OUTPUT_ADDR_WIDTH = INPUT_ADDR_WIDTH - $clog2(BUFFER_DEPTH) // Width of merged output address
) (
  input  logic                         clk,          // Clock signal
  input  logic                         srst,         // Synchronous reset (active high)
  input  logic                         wr_en_in,     // Write enable input
  input  logic [INPUT_ADDR_WIDTH-1:0]  wr_addr_in,   // Write address input
  input  logic [INPUT_DATA_WIDTH-1:0]  wr_data_in,   // Write data input
  output logic                         wr_en_out,    // Write enable output
  output logic [OUTPUT_ADDR_WIDTH-1:0] wr_addr_out,  // Write address output
  output logic [OUTPUT_DATA_WIDTH-1:0] wr_data_out   // Write data output
);

  // Internal signals for buffer tracking and management
  logic [$clog2(BUFFER_DEPTH)-1:0]      write_count;     // Counter for the number of writes in the buffer
  logic [OUTPUT_ADDR_WIDTH-1:0]         base_addr;       // Base address for the merged writes
  logic [OUTPUT_DATA_WIDTH-1:0]         merged_data;     // Buffer to hold merged data
  logic                                 write_complete;  // Signal to indicate that the buffer is full and ready to output

  generate
    if (BUFFER_DEPTH > 1) begin
      // Write count logic: Counts the number of writes in the buffer
      always_ff @(posedge clk) begin
        if (srst) 
          write_count <= '0;
        else if (wr_en_in)
          write_count <= write_count + 1;  // Increment count on write enable
      end

      // Base address logic: Captures the address of the first write in the buffer
      always_ff @(posedge clk) begin
        if (srst)
          base_addr <= '0;
          // Insert code here for capture address logic
      end

      // Merged data logic: Concatenates incoming data into the buffer
      always_ff @(posedge clk) begin
        if (srst)
          merged_data <= '0;
        else if (wr_en_in)
          // Insert code here for concatenation logic
      end

      // Write completion logic: Indicates when the buffer is full
      always_ff @(posedge clk) begin
        if (srst)
          write_complete <= 1'b0;
        else if ((write_count == (BUFFER_DEPTH - 1)) && wr_en_in)
          write_complete <= 1'b1;  // Assert completion when buffer is full
        else
          write_complete <= 1'b0;
      end

      // Insert code here for output logic

    end else begin

      // Insert code here for pass-through output logic

    end
  endgenerate

endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
