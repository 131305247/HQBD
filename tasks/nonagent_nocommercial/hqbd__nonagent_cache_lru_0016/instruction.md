Complete the Partial SystemVerilog Code for `lfu_counter_policy`. This module implements a **Least Frequently Used (LFU)** policy for cache replacement in a set-associative cache using a counter-based approach.

## Module Name: `lfu_counter_policy`

## Specifications

### Parameters
1. **NWAYS**: Number of ways in the cache (default: 4). Must be a power of 2 and at least 4.
2. **NINDEXES**: Number of indexes in the cache (default: 32). Must be a power of 2.
3. **COUNTERW**: Width of frequency counters for LFU (default: 2). Must be at least 2.

### Ports

| Port Name       | Direction | Size                          | Description                                            |
|------------------|-----------|-------------------------------|-------------------------------------------------------|
| `clock`         | Input     | 1 bit                         | Clock signal (rising edge)                            |
| `reset`         | Input     | 1 bit                         | Asynchronous reset signal, active high               |
| `index`         | Input     | `ceil(log2(NINDEXES))` bits   | Index to select the cache set                        |
| `way_select`    | Input     | `ceil(log2(NWAYS))` bits      | Cache way selected for access                        |
| `access`        | Input     | 1 bit                         | Signal indicating a cache access                     |
| `hit`           | Input     | 1 bit                         | Signal indicating a cache hit                        |
| `way_replace`   | Output    | `ceil(log2(NWAYS))` bits      | Way selected for replacement                         |

### Functionality

1. **Frequency Tracking**:
   - Maintain a **frequency counter** for each cache way to track access counts (up to `MAX_FREQUENCY`).

2. **Reset Behavior**:
   - During reset, initialize all counters to zero (`0`).

3. **Cache Access Updates**:
   - On `hit`:
     - Increment the frequency counter for the accessed way if it hasn’t already reached `MAX_FREQUENCY`.
     - If the hit way has already reached `MAX_FREQUENCY`, decrement the counters of the other ways that have a counter value higher than 2. This mechanism prevents stalling on the first way.
   - On `miss`:
     - Replace the way with the least frequently used counter.
     - Set the counter of the replaced way to `1`.

4. **Way Replacement Logic**:
   - Use a combinational circuit to determine the least frequently used way (e.g., by comparing the counters of all ways). In the event of a tie, select the way with the lower index.

5. **Single-Cycle Latency**:
   - Ensure all operations (hit/miss handling and replacement logic) complete within a single clock cycle.

### Additional Clarifications

1. **Counter Overflow Handling**:
   - Ensure the frequency counter saturates at `MAX_FREQUENCY`.

2. **Inputs and Outputs**:
   - Assume all inputs are valid, with `way_select` and `index` sized appropriately.

### Partial Code

Below is the provided partial implementation:

```systemverilog
module lfu_counter_policy #(
    parameter NWAYS = 4,
    parameter NINDEXES = 32,
    parameter COUNTERW = 2
)(
    input clock,
    input reset,
    input [$clog2(NINDEXES)-1:0] index,
    input [$clog2(NWAYS)-1:0] way_select,
    input access,
    input hit,
    output [$clog2(NWAYS)-1:0] way_replace
);

    localparam int unsigned MAX_FREQUENCY = $pow(2, COUNTERW) - 1;

    // Frequency array to track next way to be replaced
    reg [(NWAYS * COUNTERW)-1:0] frequency [NINDEXES-1:0];

    integer i, n;

    // Sequential logic for reset and frequency updates
    always_ff @ (posedge clock or posedge reset) begin
        if (reset) begin
            for (i = 0; i < NINDEXES; i = i + 1) begin
                for (n = 0; n < NWAYS; n = n + 1) begin
                    frequency[i][(n * COUNTERW) +: COUNTERW] <= COUNTERW'(0);
                end
            end
        end else begin
            if (access) begin
            
            end
        end
    end

endmodule : lfu_counter_policy
```

### Tasks for Completion

1. **Frequency Counter Updates**:
   - Implement updates to the frequency counters on `hit` and `miss` signals.

2. **Way Replacement Logic**:
   - Add logic to identify the least frequently used way, considering the minimum counter value, and assign it to `way_replace`.

3. **Comment Structure**:
   - Add structured comments for clarity, e.g., `// Set the frequency counter of the accessed way`.

4. **Validation**:
   - Test and validate the module for single-cycle latency.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
