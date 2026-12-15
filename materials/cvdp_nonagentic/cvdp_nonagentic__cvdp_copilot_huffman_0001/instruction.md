Complete the given `huffman_encoder` Verilog module is designed for efficient Huffman coding, featuring updates to the encoding table and priority-based data handling. The module incorporates single-port RAMs for code and queue management and utilizes a finite state machine (FSM) for streamlined operations.

---
### Module Overview
---
### Inputs and Outputs

**Inputs:**
1. **clk**: Synchronizes all operations within the module with the system's clock.
2. **reset (Asynchronous, Active High)**: Allows immediate, clock-independent resetting of the module for robust error recovery and initialization.
3. **data_valid**: Indicates readiness of the input data for processing.
4. **data_in [3:0]**: Represents the 4-bit symbol to be encoded, appropriate for a limited set of Huffman symbols.
5. **data_priority [1:0]**: Controls the processing order of incoming data, improving response times for critical data.
6. **update_enable**: Triggers real-time updates to the Huffman coding table, adding flexibility for adaptive coding.
7. **config_symbol [3:0]**: Identifies the symbol in the Huffman table to update.
8. **config_code [6:0]**: Sets the new Huffman code for the specified symbol.
9. **config_length [2:0]**: Specifies the length of the new Huffman code.

**Outputs:**
1. **huffman_code_out [6:0]**: Outputs the computed Huffman code.
2. **code_valid**: Signals the reliability and readiness of the output code.
3. **error_flag**: Alerts to processing or configuration errors.
---
### Module Functionality
- **Dynamic Table Updates**: Facilitates on-the-fly modifications to the Huffman coding parameters, enhancing adaptability to changing data characteristics.
- **Priority-Based Data Handling**: Implements a system where data is processed according to its urgency level, optimizing efficiency and throughput.
- **Error Detection and Management**: Identifies and manages configuration errors or processing faults, crucial for maintaining operational integrity.
---
### Memory Instantiation and Management
- **Single-Port RAMs**:
  - **Huffman Table and Code Lengths RAMs**: Store Huffman codes and their lengths, updated or accessed based on current symbol configurations.
  - **Priority Queues (High, Medium, Low)**: Manage incoming data based on its priority, written to when corresponding priority signals and `data_valid` are asserted.
- **Data Integrity and Synchronization**: Ensures that updates and accesses do not conflict, given the single-port nature of the RAMs.
---
### FSM States
1. **IDLE**: Awaits data or command inputs.
2. **PREPARE**: Checks and prepares data or updates.
3. **CHECK_UPDATE**: Validates update parameters.
4. **ENCODE**: Processes Huffman codes from the memory.
5. **OUTPUT**: Manages the output of valid Huffman codes.
6. **HANDLE_ERROR**: Addresses and signals error conditions.
7. **UPDATE_TABLE**: Applies updates to the Huffman table.
---
### Reset and Latency Considerations
- **Asynchronous Reset**: The reset is designed to be asynchronous and active high, providing immediate response capabilities for system stability and quick error recovery.
- **Latency**: Influenced by state transitions, memory access times, and priority handling. Optimizing these factors, such as streamlining the FSM and enhancing memory access strategies, can significantly reduce operational delays.
---
```
module huffman_encoder(
    input wire clk,
    input wire reset,
    input wire data_valid,
    input wire [3:0] data_in,
    input wire [1:0] data_priority,
    input wire update_enable,
    input wire [3:0] config_symbol,
    input wire [6:0] config_code,
    input wire [2:0] config_length,
    output reg [6:0] huffman_code_out,
    output reg code_valid,
    output reg error_flag
);

    // Memory Interfaces for code and queue storage
    wire [6:0] huffman_code;
    wire [2:0] code_length;
    wire [3:0] queue_high_out, queue_medium_out, queue_low_out;

    // Placeholder for RAM module instantiation
    // Placeholder for FSM and other operational logic

endmodule

module single_port_ram #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    input wire clk,
    input wire we,
    input wire [ADDR_WIDTH-1:0] addr,
    input wire [DATA_WIDTH-1:0] din,
    output reg [DATA_WIDTH-1:0] dout
);

    // Placeholder for memory storage and access logic

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
