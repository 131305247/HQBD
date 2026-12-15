Modified the **synchronous LIFO (Last-In, First-Out)**  module by supporting additional functionality for error handling and data validity indication.

### Interface of the Module `sync_lifo`

### Output Ports:
1. **`error`** (1 bit): High when an invalid operation occurs, such as a read from an empty LIFO or a write to a full LIFO.
2. **`valid`** (1 bit): High when `data_out` contains valid data following a successful read operation.

---

## Specifications:

### Write Operation:

- If `write_en` is high and the LIFO is full:
  - The `error` signal is asserted high.

### Read Operation:

- If `read_en` is high and the LIFO is empty:
  - The `error` signal is asserted high.
  - The `valid` signal is low.

## Edge Cases:
- **Overflow:** If `write_en` is asserted when the LIFO is full, no new data is written. The memory and pointer remain unchanged, and the `error` signal is asserted.
- **Underflow:** If `read_en` is asserted when the LIFO is empty, `data_out` retains its previous value, the pointer and memory remain unchanged, and the `error` signal is asserted.

---

## Additional Behavior:
- The `valid` signal indicates whether the `data_out` signal contains valid data after a read operation.
- The `error` signal indicates invalid operations such as overflow or underflow.



## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
