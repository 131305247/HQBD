Complete  the  SystemVerilog RTL for `cache_mshr` that implements Miss Status Handling Registers (MSHR). The MSHR is a critical component of a **non-blocking cache architecture**, enabling the system to handle multiple outstanding cache misses concurrently. The module must dynamically allocate entries for pending cache requests, employing a linked-list structure to efficiently manage memory resources and facilitate the tracking of multiple requests for the same cache line.
The design focuses solely on the allocation logic and will be extended to include support for fill requests and replay responses.


### **Parameters**
- **`INSTANCE_ID`** *(default = "mo_mshr")*:  
  A string identifier for the MSHR instance. This parameter allows users to assign a unique name to each instance of the MSHR module.

- **`MSHR_SIZE`** *(default = 32)*:  
  Specifies the total number of entries available in the MSHR. This defines how many pending requests can be tracked simultaneously. It should be multiples of 4.

- **`CS_LINE_ADDR_WIDTH`** *(default = 10)*:  
  The bit-width required to represent the cache line address. This parameter determines the number of unique cache lines that can be indexed.

- **`WORD_SEL_WIDTH`** *(default = 4)*:  
  Specifies the number of bits needed to select a specific word within a cache line. For example, with a cache line containing 16 words, ( log<sub>2</sub>(16) = 4 ) bits are required.

- **`WORD_SIZE`** *(default = 4)*:  
  Word size in **bytes**. It represents the number of bits in the byte enable signal for a word. This indicates which bytes within the word are active during a write operation.

---

### **Derived Parameters**
- **`TAG_WIDTH`**:  
  The bit-width of the tag portion of the address. It is calculated as:
 32 - `CS_LINE_ADDR_WIDTH`+ log2(`WORD_SIZE`) + `WORD_SEL_WIDTH` 
- **`MSHR_ADDR_WIDTH`**:
    The bit-width required to represent the MSHR index. It is calculated as:
    log2(`MSHR_SIZE`)

- **`CS_WORD_WIDTH`**: 
   word width in bits . It is calculated as WORD_SIZE * 8 
    
- **`DATA_WIDTH`**:  
  Defines the total data width for each MSHR entry. It is calculated as:
 `WORD_SEL_WIDTH` + `WORD_SIZE` + `CS_WORD_WIDTH` + `TAG_WIDTH` 

---

## Port List

| **Port Name**                            | **Direction** | **Description**                                                                               |
|------------------------------------------|---------------|-----------------------------------------------------------------------------------------------|
| `clk`                                    | Input         | Clock signal.  The design registers are triggered on its positive edge.                       |
| `reset`                                  | Input         | Active high synchronous reset signal                                                          |
| `allocate_valid`                         | Input         | Active high signal indicating a new core request for allocation.                              |
| `allocate_addr[CS_LINE_ADDR_WIDTH-1:0]`  | Input         | Cache line address of the new request.                                                        |
| `allocate_data[DATA_WIDTH-1:0]`          | Input         | Request data containing the word address, byte enable signal, write data, and tag information.|
| `allocate_rw`                            | Input         | Read/write operation type for the new request. 1'b1 = write request, 1'b0 = read request      |
| `allocate_id[MSHR_ADDR_WIDTH-1:0]`       | Output        | ID of the allocated slot.                                                                     |
| `allocate_pending`                       | Output        | Active high signal indicating if a new request is for a cache line that is already pending.   |
| `allocate_previd[MSHR_ADDR_WIDTH-1:0]`   | Output        | ID of the previous entry for the same cache line if `allocate_pending` asserted.              |
| `allocate_ready`                         | Output        | Active high signal indicating if a new request can be allocated. If MSHR isn't full           |
| `finalize_valid`                         | Input         | Active high signal  indicating a finalize operation is being requested.                       |
| `finalize_id[MSHR_ADDR_WIDTH-1:0]`       | Input         | ID of the entry being finalized.                                                              |

---
## Functional Description:

- The design includes a register for each MSHR entry for meta data with the following fields:

| Field           | Description                                                                      |
|-----------------|----------------------------------------------------------------------------------|
| valid           | Indicates if the entry is valid (active).                                        |
| cache line addr | Stores the cache line address associated with the request.                       |
| write           | Specifies the request type: 1 for write (RW) and 0 for read (RD).                |
| next            | Indicates if there is a valid next entry linked to this one.                     |
| next index      | Points to the index of the next entry in the MSHR linked to the same cache line. |

- The design utilizes a single-port RAM to store MSHR entry data, featuring a write latency of 1 cycle and a read latency of 1 cycle.
- This design should integrate seamlessly into a non-blocking cache system with 32-bit address system, where **tag access** and **MSHR access** occur in parallel. This parallel operation minimizes the critical path delay associated with tag lookup and MSHR operations by allowing the system to simultaneously determine whether the requested data is already in the cache (tag lookup) and whether there is an existing outstanding request for the same cache line in the MSHR.

### Within cache pipeline, on a core request to memory:
- In the first cycle, the MSHR must allocate **the first available** entry for the incoming core request, regardless of whether it is a hit or miss.
    - If the requested cache line address is marked as pending it means it's an outstanding miss(a cache line that is already being handled, no need to wait for tag access) thus the module sets the next pointer of the previous index to the newly allocated slot. , employing a linked list structure. 
    - The module uses leading zero counter module provided to get:
        - The index of the first available slot to allocate.
        - The index of the previous entry requesting the same cache line  
    - Example of an MSHR entries linkage where requests to 0x44 address are organized in ordered linked list
```mermaid
graph LR;
    A1[index=1, addr=0x44, next_idx= 3 ] --> B1[index=3, addr=0x44, next_idx= 4 ]
    B1 --> B2[index=4, addr=0x44, next_idx= x ]
```
- In a subsequent cycle, the cache tag access determines if the request is a hit or miss. 
    - If the request is a **cache hit**, the allocated MSHR entry is marked as invalid, releasing the slot for future use.


### Latency:
- Allocation Requests: The module introduces a latency of 1 clock cycle for each allocation request.
- Finalize Requests: The module introduces a latency of 1 clock cycle for each finalize release request.

---

```verilog 
`define NOTCONNECTED_PIN(x)   /* verilator lint_off PINCONNECTEMPTY */ \
                        . x () \
                        /* verilator lint_on PINCONNECTEMPTY */

module cache_mshr #(
    parameter INSTANCE_ID                   = "mo_mshr"             ,
    parameter MSHR_SIZE                     = 32                    ,
    parameter CS_LINE_ADDR_WIDTH            = 10                    ,
    parameter WORD_SEL_WIDTH                = 4                     ,
    parameter WORD_SIZE                     = 4                     ,
    // Derived parameters
    parameter MSHR_ADDR_WIDTH               = $clog2(MSHR_SIZE)     , // default = 5
    parameter TAG_WIDTH                     = 32 - (CS_LINE_ADDR_WIDTH+ $clog2(WORD_SIZE) + WORD_SEL_WIDTH), // default = 16
    parameter CS_WORD_WIDTH                 = WORD_SIZE * 8 ,// default = 32 
    parameter DATA_WIDTH                    = WORD_SEL_WIDTH + WORD_SIZE + CS_WORD_WIDTH + TAG_WIDTH // default =  4 + 4 + 32 + 16 = 56

    ) (
    input wire clk,
    input wire reset,

    // allocate
    input wire                          allocate_valid,
    output wire                         allocate_ready,
    input wire [CS_LINE_ADDR_WIDTH-1:0] allocate_addr,
    input wire                          allocate_rw,
    input wire [DATA_WIDTH-1:0]         allocate_data,
    output wire [MSHR_ADDR_WIDTH-1:0]   allocate_id,
    output wire                         allocate_pending,
    output wire [MSHR_ADDR_WIDTH-1:0]   allocate_previd,

    // finalize
    input wire                          finalize_valid,
    input wire [MSHR_ADDR_WIDTH-1:0]    finalize_id
);

    
   //Insert Code here for  intermediate variable initialization

    leading_zero_cnt #(
            .DATA_WIDTH (MSHR_SIZE),
            .REVERSE (1)
    ) allocate_idx (
            .data   (~entry_valid_table_q), // bit-wise invert for availabe slots
            .leading_zeros  (allocate_id_d),
            .all_zeros (full_d)
    );

    leading_zero_cnt #(
            .DATA_WIDTH (MSHR_SIZE),
            .REVERSE (1)
    ) allocate_prev_idx (
            .data   (match_with_no_next), // allocate address matches that doesn't have next address pointer
            .leading_zeros  (prev_idx),
            `NOTCONNECTED_PIN(all_zeros) // not connected
    );
    
   //Insert Code here for  MSHR RTL implementation 

endmodule


module leading_zero_cnt #(
    parameter DATA_WIDTH = 32,
    parameter REVERSE = 0 
)(
    input  [DATA_WIDTH -1:0] data,
    output  [$clog2(DATA_WIDTH)-1:0] leading_zeros,
    output all_zeros 
);
    localparam NIBBLES_NUM = DATA_WIDTH/4 ; 
    reg [NIBBLES_NUM-1 :0] all_zeros_flag ;
    reg [1:0]  zeros_cnt_per_nibble [NIBBLES_NUM-1 :0]  ;

    genvar i;
    integer k ;
    // Assign data/nibble 
    reg [3:0]  data_per_nibble [NIBBLES_NUM-1 :0]  ;
    generate
        for (i=0; i < NIBBLES_NUM ; i=i+1) begin
            always @* begin
                data_per_nibble[i] = data[(i*4)+3: (i*4)] ;
            end
        end
    endgenerate
   
    generate
        for (i=0; i < NIBBLES_NUM ; i=i+1) begin : g_nibble
            if (REVERSE) begin : g_trailing
                always @* begin
                        zeros_cnt_per_nibble[i] [1] = ~(data_per_nibble[i][1] | data_per_nibble[i][0]); 
                        zeros_cnt_per_nibble[i] [0] = (~data_per_nibble[i][0]) &
                                                      ((~data_per_nibble[i][2]) | data_per_nibble[i][1]);
                        all_zeros_flag[i] = (data_per_nibble[i] == 4'b0000);
                end
            end else begin :g_leading
                always @* begin
                    zeros_cnt_per_nibble[NIBBLES_NUM-1-i][1] = ~(data_per_nibble[i][3] | data_per_nibble[i][2]); 
                    zeros_cnt_per_nibble[NIBBLES_NUM-1-i][0] = (~data_per_nibble[i][3]) &
                                     ((~data_per_nibble[i][1]) | data_per_nibble[i][2]);
                    
                    all_zeros_flag[NIBBLES_NUM-1-i] = (data_per_nibble[i] == 4'b0000);
                end
            end
        end
    endgenerate

    
    
    reg [$clog2(NIBBLES_NUM)-1:0] index ; 
    reg [1:0]    choosen_nibbles_zeros_count ;
    reg [ $clog2(NIBBLES_NUM*4)-1:0] zeros_count_result ;
    wire [NIBBLES_NUM-1:0]         all_zeros_flag_decoded;
    
    assign all_zeros_flag_decoded[0] = all_zeros_flag[0] ;
    genvar j;
        generate
            for (j=1; j < NIBBLES_NUM; j=j+1) begin
                assign all_zeros_flag_decoded[j] = all_zeros_flag_decoded[j-1] & all_zeros_flag[j];
            end
        endgenerate

    always@ * begin
        index = 0 ;
        for ( k =0 ; k< NIBBLES_NUM ; k =k +1) begin
            index = index + all_zeros_flag_decoded[k] ;
        end
    end
    
    always@* begin
        choosen_nibbles_zeros_count = zeros_cnt_per_nibble[index]  ;  
        zeros_count_result = choosen_nibbles_zeros_count + (index <<2) ; 
    end
    
    assign leading_zeros =  zeros_count_result ;
    assign all_zeros = (data ==0) ;

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
