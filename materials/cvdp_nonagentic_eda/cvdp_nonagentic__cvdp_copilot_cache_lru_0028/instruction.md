Create a SystemVerilog Assertion to verify the **FIFO behavior** in the `fifo_policy` module. The module implements a FIFO-based cache replacement policy. Please verify that once one way is selected for replacement, after a new batch of miss cycles (not necessarily in consecutive cycles), the same way is selected for replacement again.

## Design Specifications

### Module Name: `fifo_policy`

### Parameters:
- **NWAYS**: Number of cache ways.
- **NINDEXES**: Number of cache indexes.

### Inputs:
- **clock**: System clock (rising edge).
- **reset**: Reset signal for initializing the FIFO state. Reset is active-high and asynchronous.
- **index**: Cache index, selects the set in the cache.
- **way_select**: Currently selected cache way (input, but not directly used in the FIFO logic).
- **access**: Indicates an access to the cache.
- **hit**: Indicates whether the access was a cache hit. A value of `0` indicates a miss.

### Outputs:
- **way_replace**: The cache way to be replaced is determined based on the FIFO policy. After reset, it remains unchanged until the first miss for the index occurs.

### Relevant Code Details

The `fifo_policy` module maintains a **FIFO array** that stores a pointer to the next way to be replaced for each cache index. **The pointer functions as a counter that increments on each miss.** When it reaches `NWAYS-1`, it overflows and restarts, **pointing to position `0`**.

```sv
    reg [$clog2(NWAYS)-1:0] fifo_array [NINDEXES-1:0];    
```

### Expected Behavior

An assertion failure must include an error message to help debugging.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
