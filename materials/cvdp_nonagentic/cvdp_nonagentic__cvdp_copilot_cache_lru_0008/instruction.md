Complete the given partial SystemVerilog code for the `lru_counter_policy` module. This module implements a strict Least Recently Used (LRU) policy for cache replacement in a set-associative cache using a counter-based approach.

## Module Name: `lru_counter_policy`

## Specifications

### Parameters
- **NWAYS**: Number of ways in the cache (default: 4). Must be a power of 2 and at least 4.
- **NINDEXES**: Number of indexes in the cache (default: 32). Must be a power of 2.

### Ports

| Port Name       | Direction | Size                          | Description                                           |
|------------------|-----------|-------------------------------|-------------------------------------------------------|
| `clock`         | Input     | 1 bit                         | Clock signal (rising edge)                                         |
| `reset`         | Input     | 1 bit                         | Asynchronous reset signal, active high               |
| `index`         | Input     | `ceil(log2(NINDEXES))` bits   | Index to select the cache set                        |
| `way_select`    | Input     | `ceil(log2(NWAYS))` bits      | Cache way selected for access                        |
| `access`        | Input     | 1 bit                         | Signal indicating a cache access                     |
| `hit`           | Input     | 1 bit                         | Signal indicating a cache hit                        |
| `way_replace`   | Output    | `ceil(log2(NWAYS))` bits      | Way selected for replacement                         |

## Functionality

1. Data Structure
   - Each cache way is assigned a unique counter value, stored in the recency array. Specifically:
     - `recency[index]` holds the counters for all ways of a given cache index.
     - The counters are stored in a contiguous form defined by the range `[(NWAYS * $clog2(NWAYS))-1:0]`, where each counter has a size of `$clog2(NWAYS)` bits. Individual counters can be accessed using the `+:` operator.
2. Initialization (Reset Behavior):
   - During reset, counters for all ways are initialized to a unique value (0 to `NWAYS-1`) in ascending order.
3. Cache Access (Hit or Miss):
   - On cache `hit`:
     - The accessed way's counter is set to the maximum value (`NWAYS-1`), making it the most recently used.
     - All counters with a value greater than the previous value of the accessed way are decremented.
   - On cache miss:
     - The way with the minimum counter value (0) is selected for replacement (`way_replace`).
     - The counter for the replaced way is set to the maximum value, and counters greater than the previous value of the replaced way are decremented.
4. Single-Cycle Latency: 
   - All operations (hit or miss updates) are performed within a single clock cycle.
5. Behavior for Input Validity: 
   - Inputs such as `way_select` and `index` are guaranteed to be valid.
   - The module assumes all bits of `way_select` and `index` are used, as they are sized appropriately (`ceil(log2(NWAYS))` and `ceil(log2(NINDEXES))`, respectively).
6. Replacement Logic: 
   - The logic to identify the least recently used (LRU) way for replacement should be implemented efficiently using combinational constructs.

## Additional Clarifications

- **Clock Domain**: The clock operates on the **rising edge**.
- **Sequential Logic**: All updates to the `recency` array and outputs are synchronized to the clock.
- **Constraints**: Assume all inputs are valid during normal operation.

## Provided Code

Below is the partially implemented SystemVerilog code, which includes the `recency` array declaration and reset logic:

```systemverilog
module lru_counter_policy #(
    parameter NWAYS = 4,
    parameter NINDEXES = 32
)(
    input clock,
    input reset,
    input [$clog2(NINDEXES)-1:0] index,
    input [$clog2(NWAYS)-1:0] way_select,
    input access,
    input hit,
    output [$clog2(NWAYS)-1:0] way_replace
);

    reg [(NWAYS * $clog2(NWAYS))-1:0] recency [NINDEXES-1:0];

    wire lru_slot_found;
    wire [$clog2(NWAYS)-1:0] lru_slot;

    integer i, n;

    always_ff @ (posedge clock or posedge reset) begin
        if (reset) begin
            for (i = 0; i < NINDEXES; i = i + 1) begin
                for (n = 0; n < NWAYS; n = n + 1) begin
                    recency[i][(n * $clog2(NWAYS)) +: $clog2(NWAYS)] <= $clog2(NWAYS)'(n);
                end
            end
        end else begin

        end
    end

endmodule : lru_counter_policy
```

## Expected Enhancements

1. **Recency Array Update Logic**:
   - Implement updates to the `recency` array on a cache hit to set the accessed way to `NWAYS-1` and decrement other counters as specified.

2. **Way Replacement Logic**:
   - Implement logic to determine the way with the minimum counter value (`lru_slot`) for cache replacement and assign it to `way_replace`.

3. **Single-Cycle Latency Guarantee**:
   - Ensure all updates are completed within one clock cycle.

4. **Comment Placement**:
   - Add structured comments for readability, e.g., `// Recency Update Logic` and `// Replacement Logic`.

## Deliverables

Provide the complete RTL implementation of the `lru_counter_policy` module with:

1. Fully implemented `recency` array update logic.
2. Combinational logic for LRU replacement (`way_replace`).
3. Single-cycle latency for all operations.
4. Clean and modular code with structured comments.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
