Create a SystemVerilog Assertion to verify that for a given index, once one of its way counters has reached the
maximum frequency, it remains possible for this same way to eventually be selected for replacement in the future.
This is a liveness check. The assertion should be designed to allow verification of any index or way during
simulation.

## Design Specifications

### Module Name: `lfu_counter_policy`

### Parameters
1. **NWAYS**: Number of ways in the cache (default: 4). Must be a power of 2 and at least 4.
2. **NINDEXES**: Number of indexes in the cache (default: 32). Must be a power of 2.
3. **COUNTERW**: Width of frequency counters for LFU (default: 2). Must be at least 2.

### Ports

| Port Name       | Direction | Size                          | Description                                          |
|-----------------|-----------|-------------------------------|------------------------------------------------------|
| `clock`         | Input     | 1 bit                         | Clock signal (rising edge)                           |
| `reset`         | Input     | 1 bit                         | Asynchronous reset signal, active high               |
| `index`         | Input     | `ceil(log2(NINDEXES))` bits   | Index to select the cache set                        |
| `way_select`    | Input     | `ceil(log2(NWAYS))` bits      | Cache way selected for access                        |
| `access`        | Input     | 1 bit                         | Signal indicating a cache access                     |
| `hit`           | Input     | 1 bit                         | Signal indicating a cache hit                        |
| `way_replace`   | Output    | `ceil(log2(NWAYS))` bits      | Way selected for replacement                         |

### Relevant Code Details

The `lfu_counter_policy` module maintains a frequency file that stores bit arrays for each cache index. Each bit array
contains one counter per way, with the counter size defined by `COUNTERW`.

```sv
    reg [(NWAYS * COUNTERW)-1:0] frequency [NINDEXES-1:0];
```

### Expected Behavior

An assertion failure must include an error message with details helpful for debugging.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
