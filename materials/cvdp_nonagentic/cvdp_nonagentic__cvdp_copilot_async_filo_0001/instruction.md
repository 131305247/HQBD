Complete the given partial System Verilog module `async_filo` to implement an Asynchronous FILO (First-In-Last-Out) design. The module provides a configurable buffer depth and data width, enabling asynchronous operations with separate write (`w_clk`) and read (`r_clk`) clocks. The FILO ensures the correct LIFO behavior with proper handling of full and empty flags. This design includes a synchronized pointer scheme to manage asynchronous data transfers between the write and read domains.

### Functionality

  - **Write Operation**: 
    - Data is written sequentially to the FILO buffer using the write clock (`w_clk`) at locations indicated by the write pointer (`w_ptr`).
    - On a valid push operation and when the FILO is not full, the pointer (`w_ptr`) increments, and the data is stored in the buffer.

  - **Read Operation**: 
    - Data is read in reverse order using the read clock (`r_clk`) from locations indicated by the read pointer (`r_ptr`).
    - On a valid pop operation and when the FILO is not empty, the pointer (`r_ptr`) decrements, and the data is output.

  - **Full and Empty Flags:**

    - `w_full` is asserted when the write pointer reaches the buffer's maximum capacity (DEPTH).
    - `r_empty` is asserted when the read pointer aligns with the synchronized write pointer.

The algorithm of the Async FILO to be followed in the RTL design is given below:

### Algorithm

    1.  Initialization:

    - When the `w_rst` or `r_rst` are HIGH, the write pointer (`w_ptr`), read pointer (`r_ptr`), and associated counters are reset to zero. Flags (`r_empty`, `w_full`) are initialized to indicate the FILO's state.
    - FILO starts as empty with `r_empty=1` and `w_full=0`.

    2. Write Operation:

    - On a rising edge of `w_clk`, if push is asserted and the FILO is not `full`:
      - The `data_in` is written to the memory location addressed by `w_ptr`.
      - The write pointer (`w_ptr`) increments, updating the FILO state.

    3. Read Operation:

    - On a rising edge of `r_clk`, if `pop` is asserted and the FILO is not `empty`:
      - The `r_data` is fetched from the memory location addressed by `r_ptr`.
      - The read pointer (`r_ptr`) decrements, updating the FILO state.
     
    4. Synchronization:

    - The `w_ptr` and `r_ptr` are converted to gray code for clock domain synchronization.
    - Synchronized pointers (`wq2_rptr` and `rq2_wptr`) ensure proper data handling across asynchronous clock domains.

    5. Full and Empty Flags:

    - The `w_full` flag is asserted when the write counter (`w_count_bin`) indicates the buffer is full.
    - The `r_empty` flag is asserted when the read counter (`r_count_bin`) matches the synchronized write counter (`rq2_wptr`).

### Example Computation

**Initialization:**
   - DATA_WIDTH = 16
   - DEPTH = 8
   - `w_ptr = 0`, `r_ptr = 0`, `w_full = 0`, `r_empty = 1`.

**Push Operations:**

  - Push operation 1:
      - Write 10 at mem[`w_ptr=0`].
      - Increment `w_ptr` by 1.
      - Flags: `r_empty=0`, `w_full=0`.

  - Push operation 2:
      - Write 20 at mem[`w_ptr=1`].
      - Increment `w_ptr` by 1.
      - Flags: `r_empty=0`, `w_full=0`.

  - Push operation 3:
      - Write 30 at mem[`w_ptr=2`].
      - Flags: `r_empty=0`, `w_full=0`.

**Pop Operations:**
  - Initialize `r_ptr` = `w_ptr` = 2
  - Pop operation 1:
      - Read mem[`r_ptr=2`] → `r_data = 30`.
      - Decrement `r_ptr` by 1.
      - Flags: `r_empty=0`, `w_full=0`.

  - Pop operation 2:
      - Read mem[`r_ptr=1`] → `r_data = 20`.
      - Decrement `r_ptr` by 1.
      - Flags: `r_empty=0`, `w_full=0`.

  - Pop operation 3:
      - Read mem[`r_ptr=0`] → `r_data = 10`.
      - Flags: `r_empty=1`, `w_full=0`.

### Partial System Verilog Code
 
```systemverilog      
  module async_filo #(
    parameter DATA_WIDTH = 16,
    parameter DEPTH      = 8
  ) (
    input                         w_clk,    // Write clock
    input                         w_rst,    // Write reset
    input                         push,     // Push signal
    input                         r_rst,    // Read reset
    input                         r_clk,    // Read clock
    input                         pop,      // Pop signal
    input        [DATA_WIDTH-1:0] w_data,   // Data input for push
    output logic [DATA_WIDTH-1:0] r_data,   // Data output for pop
    output logic                  r_empty,  // Empty flag
    output logic                  w_full    // Full flag
  );


    logic [DATA_WIDTH-1:0] mem[0:DEPTH-1];

    logic [$clog2(DEPTH):0] w_ptr, r_ptr;  
    logic [$clog2(DEPTH):0] w_count_bin, r_count_bin;  
    logic [$clog2(DEPTH):0] wq2_rptr, rq2_wptr;  
   

     always_ff @(posedge w_clk, posedge w_rst) begin
     if (w_rst) begin
      w_count_bin <= 0;
      w_ptr       <= 0;
      end
      else begin 

     // Insert code here for Push Logic 

     end

    always_ff @(posedge r_clk, posedge r_rst) begin
    if (r_rst) begin
      r_count_bin <= 0;
      r_ptr       <= 0;
     end
    else begin

    // Insert code here for POP logic

   end 

   always_ff @(posedge r_clk or posedge r_rst) begin
   if (r_rst) begin
   r_empty <= 1;
   else 

      // Insert code here for  Empty Flag Logic
    
   end 

   always_ff @(posedge w_clk or posedge w_rst) begin
   if (w_rst) begin
   w_full <= 0;
   end else begin

    // Insert code here for  Full Flag Logic

endmodule


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
