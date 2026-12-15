Complete the ping_pong_buffer SystemVerilog module utilizing dual-port memory to enable high-throughput and low-latency data processing. This module should feature two memory banks that alternate between reading and writing operations, seamlessly toggling to maintain continuous data flow. Essential to the design are buffer full and empty indicators, efficient pointer management, and robust control logic for buffer switching. 

---
**Interface Overview**:
- **Inputs**:
  - `clk`: Clock input that synchronizes the operations within the module.
  - `rst_n`: Asynchronous reset, active low, which resets the module to a known state rapidly.
  - `write_enable`: Signal that allows data to be written into the currently active buffer.
  - `read_enable`: Signal that enables reading data from the currently active buffer.
  - `data_in [7:0]`: 8-bit data input stored in the buffer.
- **Outputs**:
  - `data_out [7:0]`: 8-bit data output read from the buffer.
  - `buffer_full`: Signal indicating that the buffer has reached its full capacity.
  - `buffer_empty`: Signal indicating that the buffer has no available data to be read.
  - `buffer_select`: Flag indicating which buffer (0 or 1) is currently active for reading.
---
**Functional Capabilities**:
1. **Dual Buffer System**:
   - The module employs two instances of `dual_port_memory` to facilitate alternate writing and reading, ensuring continuous data processing without operational halts.
2. **Writing Operations**:
   - Manages data writes to the active buffer, which is dictated by `buffer_select`. It prevents writing when the buffer is declared full.
   - Utilizes modulo operations for wrapping write pointers at the buffer's depth, allowing cyclic and efficient use of buffer space.
   - Buffer selection toggles when one buffer reaches capacity, seamlessly managing buffer utilization.
3. **Reading Operations**:
   - Data is read from the buffer designated by `buffer_select`.
   - Pointer wrapping for reading is managed similarly to writing, enabling continuous access to the buffer.
   - Buffer selection toggles upon reaching the end of a buffer during reading, ensuring continuous data availability.
   - Dynamically updates the buffer states (`buffer_empty`) to reflect the data availability accurately.
4. **Buffer Switching Mechanism**:
   - Critically, the module toggles `buffer_select` upon the read pointer reaching the end of a buffer, seamlessly transitioning the active buffer. This switching is essential for maintaining non-stop data flow, allowing continuous operation without pausing for buffer management.
5. **Buffer Management**:
   - The module actively manages `buffer_full` and `buffer_empty` states using pointer comparisons, efficiently preventing data overflow and optimizing data throughput.
6. **Reset Behavior**:
   - On reset (when `rst_n` is asserted low), all operational pointers (write and read pointers) are reset to zero, `buffer_select` is cleared (set to 0), `buffer_full` is reset (cleared), and `buffer_empty` is asserted (set to 1). This ensures the module restarts cleanly and predictably whenever reset is invoked, enabling rapid recovery and initialization.
---
**Latency Considerations**:
- Designed to minimize latency through simultaneous read and write operations enabled by dual-port memories.
- Efficient pointer management and buffer toggling reduce processing delays, ensuring quick data access.
---
**Performance Insights**:
- The design's dual-buffer structure and proactive buffer state management contribute to a high-performance environment, crucial for systems requiring minimal operational delays such as real-time processing and high-speed data acquisition.
---
```
module ping_pong_buffer (
    input logic clk,
    input logic rst_n,
    input logic write_enable,
    input logic read_enable,
    input logic [7:0] data_in,
    output logic [7:0] data_out,
    output logic buffer_full,
    output logic buffer_empty,
    output reg buffer_select
);

    localparam DEPTH = 256; 
    localparam ADDR_WIDTH = 8; 

    logic [ADDR_WIDTH-1:0] write_ptr, read_ptr; 
    logic [7:0] data_out0, data_out1; 

    // Dual port memories are instantiated here
    dual_port_memory memory0 (
        // Connection ports will be defined here
    );

    dual_port_memory memory1 (
        // Connection ports will be defined here
    );

    always_ff @(posedge clk or negedge rst_n) begin
        // Reset and state management logic to be defined here
    end

    // Logic for handling read and write operations to be added here

    // Output assignment to be defined here
endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
