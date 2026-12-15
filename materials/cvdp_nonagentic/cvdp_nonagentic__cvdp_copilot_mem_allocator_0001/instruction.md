## Design a Memory Allocator Using a Leading Zero Count Module
 The `cvdp_copilot_mem_allocator` module dynamically manages a pool of resources, enabling the acquisition and release of resource slots. It uses a bitmask (`free_slots`) to track the availability of resource slots. The module uses **the provided  `cvdp_leading_zero_cnt`** to track the first available slot (starting from the least significant bit). The module provides signals indicating whether the allocator is empty or full. 

   `cvdp_leading_zero_cnt` module calculates the number of trailing zeros in a given `DATA_WIDTH`-bit input. It computes the total trailing zero count. `all_zeros` is high whenever input data is zero.

Complete the provided design using SystemVerilog to achieve the following functionality:

### Parameters:
- `SIZE` (default: 4): Specifies the total number of resource slots managed by the allocator. It must be a positive integer and a multiple of 4.
-  `ADDRW`: Specifies the bit width of the address required to index all slots. Computed as ceil(log2(SIZE)).

### Inputs:
   - `clk`: System clock signal. The design is synchronized to the positive edge of this clock
   - `reset`: Active-high synchronous reset signal.
   - `acquire_en`: Active-high enable signal for a resource allocation request.
   - `release_en`: Active-high enable signal for a resource deallocation request.
   - `release_addr[ADDRW-1:0]`: Address of the slot to be released.

### Outputs:
   - `acquire_addr[ADDRW-1:0]`: Represents the address of the next available resource slot for allocation. It will be 0 after if the reset is high and index of the least significant free slot after that. The value is invalid (left undefined) when `full` is asserted.
   - `empty`: High if all slots are free, low otherwise.
   - `full`: High if no slots are available, low otherwise.

### Behavior
#### Reset Behavior
- On reset, when reset is asserted
    -  All slots are marked as free (free_slots initialized to all 1s).
    - acquire_addr is set to 0.(indicating first available slot when requested)
    - empty is set to 1 (all slots are free).
    - full is set to 0 (slots are not fully occupied).

#### Resource Allocation and Release
- The first available address, (if all slots are not allocated), is always available on `acquire_addr` output signal. (If all slots are allocated, leave `acquire_addr` undefined)
- When `acquire_en` is asserted:
    - The slot specified by `acquire_addr` in `free_slots_n` is cleared **combinationally**.
- When `release_en` is asserted:
    - The slot specified by `release_addr` is marked as free in `free_slots_n` **combinationally**.
- `free_slots_n` is registered on the posedge of `clk` in `free_slots` register **sequentially** to mark the slot as allocated or released.
- The module **precomputes** the first available slot. Leading zero counter module initialized with correct parameters, **combinationally** updates `free_index` using the updated `free_slots_n`. 
- The `acquire_addr` output is **updated in the next clock cycle**, registering `free_index`, to ensure the address is ready and maintained for the **next acquire request**.


#### Empty and Full Signals
- `empty` is asserted high when all slots are free. Updated **sequentially** after `release_en` asserted for the last allocated slot.
- `full` is asserted high when no slots are available for allocation. Updated **sequentially** after an acquire request allocates the last available slot.

### Interface Constraints and Assumptions:
-  Assume `acquire_en` and `release_en` are not asserted simultaneously.(One signal can be asserted immediately after the other is deasserted)
- The `release_en` signal will only be asserted for addresses that were previously allocated. 
- If the `full` signal is asserted high, indicating no available slots, `acquire_en` will not be asserted.
``` verilog
module cvdp_copilot_mem_allocator #(
    parameter SIZE  = 4,
    parameter ADDRW = $clog2(SIZE)
) (
    input  wire             clk,
    input  wire             reset,

    input  wire             acquire_en,    
    output wire [ADDRW-1:0] acquire_addr,      
    
    input  wire             release_en,
    input  wire [ADDRW-1:0] release_addr,    
    
    output wire             empty,
    output wire             full    
);
    reg [SIZE-1:0] free_slots, free_slots_n;
    reg [ADDRW-1:0] acquire_addr_r;
    reg empty_r, full_r;    
    wire [ADDRW-1:0] free_index;
    wire full_d;
    
    /* Leading zero counter instantiation */
    cvdp_leading_zero_cnt #(
        // Insert Code here for declaring parameters
        ) free_slots_sel (
            .data   (free_slots_n),
            .leading_zeros  (free_index),
            .all_zeros (full_d)
        ); 
    //Insert Code here for memory allocation logic
   
    
endmodule

module cvdp_leading_zero_cnt #(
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
        for (i=0; i < NIBBLES_NUM ; i=i+1) begin
            if (REVERSE) begin
                always @* begin
                        zeros_cnt_per_nibble[i] [1] = ~(data_per_nibble[i][1] | data_per_nibble[i][0]); 
                        zeros_cnt_per_nibble[i] [0] = (~data_per_nibble[i][0]) &
                                                      ((~data_per_nibble[i][2]) | data_per_nibble[i][1]);
                        all_zeros_flag[i] = (data_per_nibble[i] == 4'b0000);
                end
            end else begin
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
