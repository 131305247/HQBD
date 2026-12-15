Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `cvdp_copilot_mem_allocator` module. The assertions should ensure that the module dynamically manages a pool of resources, enabling the acquisition and release of resource slots. The design uses a bitmask (free_slots) to track the availability of resource slots. The module uses the provided cvdp_leading_zero_cnt to track the first available slot (starting from the least significant bit) and provides signals indicating whether the allocator is empty or full.

## **RTL Design Overview**  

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

####  `cvdp_leading_zero_cnt` module functionality:
`cvdp_leading_zero_cnt` module calculates the number of trailing zeros in a given `DATA_WIDTH`-bit input. It computes the total trailing zero count. `all_zeros` is high whenever input data is zero.

#### Reset Behavior
- On reset, when reset is asserted
    - All slots are marked as free (free_slots initialized to all 1s).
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
- The `release_en` signal will only be asserted for addresses that were previously allocated. 
- If the `full` signal is asserted high, indicating no available slots, `acquire_en` will not be asserted.

## Assertion Details

- **Size Alignment:**  
  Verify that the `SIZE` parameter is a multiple of four.

- **Release Operations:**  
  - Ensure that a release request does not target an empty slot.
  - Confirm that after a release request, the `free_slots` array is updated for the given `release_addr`.
  - Ensure that when `release_en` is asserted, the system is not in an empty state.

- **Acquisition Operations:**  
  - Verify that when `acquire_en` is asserted, on the following cycle the address stored in `acquire_addr_r` is updated in the `free_slots` array to indicate acquisition.
  - Ensure that when `acquire_en` is high, the system is not in a full state.
 
## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
