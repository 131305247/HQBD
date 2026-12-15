# Instruction Cache Controller

Complete the given partial System Verilog RTL for an Instruction Cache Controller using a hierarchical design structure. The instruction cache controller manages interactions between the L1 cache and external memory, resolving cache hits and misses utilizing a tag controller and multiple RAM blocks. The goal is to ensure correct handling of memory accesses, tag management, and unaligned data handling.
### **Interface**
### 1. Module Name: instruction_cache_controller
#### **Inputs**
- **clk**: The clock signal ensures all sequential operations are synchronized and triggers updates on the rising edge.
- **rst**: The active-high asynchronous reset signal initializes all states and outputs to their default values immediately when asserted.
- **io_mem_ready**: A 1-bit handshake signal from memory indicating that the memory is ready to accept a request or provide data.
- **[17:0] l1b_addr**: An 18-bit address input from the L1 cache, where the higher 9 bits represent the tag for validation and the lower 9 bits specify the block offset.
- **[7:0] ram256_t0_data**: An 8-bit data input from Tag RAM 0, containing tag or validity information for a specific cache line. This input is used to determine whether the requested data is valid and matches the tag of the cache line.
- **[7:0] ram256_t1_data**: An 8-bit data signal from Tag RAM 1, containing tag or validity information for a different cache line. This input is used to determine whether the requested data is valid and matches the tag of the cache line.
- **[15:0] ram512_d0_data**: A 16-bit signal from Data RAM 0 representing the lower half of cached block data.
- **[15:0] ram512_d1_data**: A 16-bit signal from Data RAM 1 providing the upper half of cached block data.

#### **Outputs**
- **io_mem_valid**: A 1-bit signal is asserted when a valid memory request is issued by the controller to fetch data during a cache miss.
- **[16:0] io_mem_addr**: A 17-bit signal specifying the external memory address for reading or writing data during memory transactions.
- **l1b_wait**: A 1-bit signal asserted to notify the L1 cache to pause new requests while the controller resolves a miss or fetches data.
- **[31:0] l1b_data**: A 32-bit output signal combining data from Data RAM 0 and Data RAM 1, adjusted for unaligned accesses if required.
- **ram256_t0_we**: A 1-bit write enable signal for Tag RAM 0, activated during cache updates to store new tags or validity bits.
- **[7:0] ram256_t0_addr**: An 8-bit address output for Tag RAM 0, specifying the location to access or modify a tag or validity bit.
- **ram256_t1_we**: A 1-bit write enable signal for Tag RAM 1, used to update tags or validity bits in another cache line.
- **[7:0] ram256_t1_addr**: An 8-bit address output for Tag RAM 1, specifying the address for tag or validity bit access or modification.
- **ram512_d0_we**: A 1-bit write enable signal for Data RAM 0, used to store the lower half of a cache line during updates.
- **[8:0] ram512_d0_addr**: A 9-bit address output for Data RAM 0, identifying the memory location for reading or writing the lower half of a cache line.
- **ram512_d1_we**: A 1-bit write enable signal for Data RAM 1, activated to store the upper half of a cache line.
- **[8:0] ram512_d1_addr**: A 9-bit address output for Data RAM 1, specifying the location for accessing or modifying the upper half of a cache line.

### 2. Module Name: tag_controller
#### **Inputs**
- **clk**: A 1-bit clock signal that synchronizes all operations in the module. The module updates its internal states and outputs on the rising edge of this signal.
- **rst**: A 1-bit active-high asynchronous reset signal that initializes the module to its default state when asserted.
- **write_enable**: A 1-bit input signal that enables writing new tag and validity information into the tag memory when asserted.
- **[8:0] write_addr**: A 9-bit input address specifying the location in the tag memory where new tag and validity data should be written.
- **[7:0] read_addr_0**: An 8-bit input address that specifies the location in the first tag memory block to retrieve tag and validity information.
- **[7:0] read_addr_1**: An 8-bit input address that specifies the location in the second tag memory block to retrieve tag and validity information.
- **[7:0] data_in_0**: An 8-bit input signal providing tag or validity information from the first tag memory block for validation purposes.
- **[7:0] data_in_1**: An 8-bit input signal providing tag or validity information from the second tag memory block for validation purposes.

#### **Outputs**
- **[8:0] data_out_0**: A 9-bit output signal combining the tag and validity bit retrieved from the first tag memory block.
- **[8:0] data_out_1**: A 9-bit output signal combining the tag and validity bit retrieved from the second tag memory block.
- **write_enable_0**: A 1-bit output signal that enables writing tag and validity information into the first tag memory block.
- **write_enable_1**: A 1-bit output signal that enables writing tag and validity information into the second tag memory block.
- **[7:0] addr_out_0**: An 8-bit output signal specifying the address in the first tag memory block to read or write data.
- **[7:0] addr_out_1**: An 8-bit output signal specifying the address in the second tag memory block to read or write data.

## Design Overview

### `instruction_cache_controller`
1. **State Machine**:
    - The FSM operates in multiple states to handle cache hits and misses:
      - **IDLE**: The controller is ready to process new L1 cache requests.
      - **READMEM0**: Initiates a memory fetch for the first part of a cache line on a miss.
      - **READMEM1**: Fetches the second part of the cache line from memory.
      - **READCACHE**: Processes fetched data and checks for validity.
    - State transitions occur based on memory readiness and cache lookup results.

2. **Cache Line Management**:
    - The controller interacts with the tag controller to validate cache lines.
    - On a cache miss, it updates tags and validity bits and fetches the required cache line from memory.

3. **Data Handling**:
    - Data from memory or the cache is returned to the L1 cache.
    - Unaligned accesses are supported by swapping data parts based on the least significant bit (LSB) of the input address.

### `tag_controller`
1. **Tag Validation**:
    - The module retrieves tag and validity information from two separate tag memory blocks using the input addresses. The output signals combine the retrieved tag and validity information for validation purposes.

2. **Tag Updates**:
    - When a cache miss occurs, the module updates the tag memory with new tag and validity data. The input address and enable signals determine the location and whether the write operation occurs.

3. **Memory Interaction**:
    - The module controls address selection and write enable signals for the tag memory blocks to perform read or write operations as required.

## Implementation Instructions

### `instruction_cache_controller`
1. **State Machine Logic**:
    - Implement state transitions for handling cache hits, misses, and fetching data from memory. Ensure smooth transitions between IDLE, memory fetch, and data validation states.

2. **Unaligned Access Handling**:
    - Add logic to handle unaligned memory accesses by rearranging data appropriately before output.

3. **Memory Operations**:
    - Enable memory read/write signals during fetch operations and ensure fetched data is stored in the cache memory.

### `tag_controller`
1. **Address Decoding**:
    - Implement address decoding for reading and writing tag data from/to the SRAM.

2. **Tag and Valid Bit Output**:
    - Combine tag and valid bits during read operations for cache validation checks.

3. **Write Logic**:
    - Ensure correct writing of tag and valid bits during updates or cache line replacements.

## Assumptions
1. The module assumes all input signals are valid and synchronized to the clock.
2. Cache size and associativity are fixed, with tags and data stored in dedicated RAM blocks.
3. Unaligned data handling is required, and correctness is verified based on input address alignment.

```
module instruction_cache_controller (
    input  wire        clk,                // Clock signal
    input  wire        rst,                // Reset signal

    output reg         io_mem_valid,       // Indicates that memory operation is valid
    input  wire        io_mem_ready,       // Indicates that memory is ready for the operation
    output reg  [16:0] io_mem_addr,        // Address for memory operation

    output reg         l1b_wait,           // Indicates if the L1 cache is still waiting for data
    output wire [31:0] l1b_data,           // Data output from the L1 cache
    input  wire [17:0] l1b_addr,           // Address of the L1 cache (18-bits)

    // RAM256_T0 (Tag Memory 0)
    output wire       ram256_t0_we,        // Write enable for the RAM256_T0 (Tag RAM 0)
    output wire [7:0] ram256_t0_addr,      // Address for the RAM256_T0 (Tag RAM 0)
    input  wire [7:0] ram256_t0_data,      // Data read from the RAM256_T0 (Tag RAM 0)

    // RAM256_T1 (Tag Memory 1)
    output wire       ram256_t1_we,        // Write enable for the RAM256_T1 (Tag RAM 1)
    output wire [7:0] ram256_t1_addr,      // Address for the RAM256_T1 (Tag RAM 1)
    input  wire [7:0] ram256_t1_data,      // Data read from the RAM256_T1 (Tag RAM 1)

    // RAM512_D0 (Data Memory 0)
    output wire        ram512_d0_we,       // Write enable for the RAM512_D0 (Data RAM 0)
    output wire [8:0]  ram512_d0_addr,     // Address for the RAM512_D0 (Data RAM 0)
    input  wire [15:0] ram512_d0_data,     // Data read from the RAM512_D0 (Data RAM 0)

    // RAM512_D1 (Data Memory 1)
    output wire        ram512_d1_we,       // Write enable for the RAM512_D1 (Data RAM 1)
    output wire [8:0]  ram512_d1_addr,     // Address for the RAM512_D1 (Data RAM 1)
    input  wire [15:0] ram512_d1_data      // Data read from the RAM512_D1 (Data RAM 1)
);
    wire [15:0] data_0;
    wire [15:0] data_1;

     //  Insert code here to perform unaligned accesses.

    localparam TAG_BITS = 8;
    localparam ADR_BITS = 9;

    localparam IDLE      = 3'd0,
               READMEM0  = 3'd1,
               READMEM1  = 3'd2,
               READCACHE = 3'd3;

    reg [2:0] state, next_state;
    reg [ADR_BITS-1:0] addr_0, addr_1;
    reg write_enable;

    wire [ADR_BITS-1:0] data_addr_0 = l1b_addr[17:9] + {{8{1'b0}}, l1b_addr[0]};
    wire [ADR_BITS-1:0] data_addr_1 = l1b_addr[17:9];

    wire valid_0, valid_1;
    wire [TAG_BITS-1:0] tag_0, tag_1;

    wire data_0_ready = (l1b_addr[17:9] == tag_0) && valid_0;
    wire data_1_ready = (l1b_addr[17:9] == tag_1) && valid_1;


    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            write_enable <= 1'b0;
            addr_0 <= {ADR_BITS{1'b0}};
            addr_1 <= {ADR_BITS{1'b0}};
        end else begin
            if ((state == READMEM0 || state == READMEM1) && io_mem_ready) begin
                write_enable <= 1'b1;
            end else begin 
                write_enable <= 1'b0;
            end
            state <= next_state;
            addr_0 <= data_addr_0;
            addr_1 <= data_addr_1;
        end
    end

    // Insert code here to perform State machine logic
    // Insert code here to perform Drive outputs for memory


    tag_controller tag_ctrl (
        .clk(clk),
        .rst(rst),
        .write_enable(write_enable),
        .write_addr(io_mem_addr[ADR_BITS-1:0]),
        .data_0_out({valid_0, tag_0}),
        .read_addr_0(data_addr_0[7:0]),
        .data_1_out({valid_1, tag_1}),
        .read_addr_1(data_addr_1[7:0]),
        .ram_t0_we(ram256_t0_we),
        .ram_t0_addr(ram256_t0_addr),
        .ram_t0_data(ram256_t0_data),
        .ram_t1_we(ram256_t1_we),
        .ram_t1_addr(ram256_t1_addr),
        .ram_t1_data(ram256_t1_data)
    );

endmodule


module tag_controller (
   input wire clk,                     // Clock signal
   input wire rst,                     // Reset signal

   // Port 0: Write operation (W)
   input wire       write_enable,      // Enable write operation
   input wire [8:0] write_addr,        // Write address (9 bits)

   // Port 0: Read operation for address 0 (R)
   output reg [8:0] data_0_out,        // Data output for read operation on address 0 (9 bits)
   input  wire [7:0] read_addr_0,      // Read address for tag memory 0 (8 bits)

   // Port 1: Read operation for address 1 (R)
   output reg [8:0] data_1_out,        // Data output for read operation on address 1 (9 bits)
   input  wire [7:0] read_addr_1,      // Read address for tag memory 1 (8 bits)

   // RAM256_T0 (Tag Memory 0)
   output reg       ram_t0_we,         // Write enable for the RAM256_T0 (Tag RAM 0)
   output reg [7:0] ram_t0_addr,       // Address for the RAM256_T0 (Tag RAM 0)
   input  wire [7:0] ram_t0_data,      // Data read from the RAM256_T0 (Tag RAM 0)

   // RAM256_T1 (Tag Memory 1)
   output reg       ram_t1_we,         // Write enable for the RAM256_T1 (Tag RAM 1)
   output reg [7:0] ram_t1_addr,       // Address for the RAM256_T1 (Tag RAM 1)
   input  wire [7:0] ram_t1_data       // Data read from the RAM256_T1 (Tag RAM 1)
);
   reg [511:0] RAM;

   wire [7:0] tag_0_data;
   wire [7:0] tag_1_data;

   wire [7:0] tag_addr_0 = write_enable ? write_addr[7:0] : read_addr_0;
   wire [7:0] tag_addr_1 = write_enable ? write_addr[7:0] : read_addr_1;

   always @(posedge clk or posedge rst) begin
       if (rst) begin
           RAM <= 0;
           ram_t0_we <= 1'b0;  
           ram_t1_we <= 1'b0;  
           ram_t0_addr <= 8'b0; 
           ram_t1_addr <= 8'b0; 
           data_0_out <= 9'b0;
           data_1_out <= 9'b0;
       end else if (write_enable) begin
           RAM[write_addr[7:0]] <= 1'b1;
       end
   end

   assign tag_0_data = ram_t0_data;
   assign tag_1_data = ram_t1_data;

   always @(*) begin
      // Insert code here to perform tag SRAM address decoding
      // Insert code here to perform tag and valid bit outputs
      // Insert code here to perform tag write enable logic

   end

endmodule
```


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
