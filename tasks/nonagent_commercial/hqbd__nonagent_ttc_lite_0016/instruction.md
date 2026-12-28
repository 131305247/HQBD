Create SystemVerilog Assertions to verify the functional correctness of the `ttc_counter_lite` module. The properties should ensure that:

- **Interval Mode Reset:**  
   When `enable` and `interval_mode` are asserted, and `count` reaches `match_value`, the counter must reset to `reload_value` on the next clock cycle.

- **Match Value Write:**  
   When an AXI write occurs to the `ADDR_MATCH_VALUE` register, the `match_value` register should correctly update to `axi_wdata[15:0]`.

- **Reload Value Write:**  
   When an AXI write occurs to the `ADDR_RELOAD_VALUE` register, the `reload_value` register should correctly update to `axi_wdata[15:0]`.

- **Control Register Write:**  
   When an AXI write occurs to the `ADDR_CONTROL` register, the control signals (`enable`, `interval_mode`, `interrupt_enable`, `interrupt_clear`) should correctly update according to `axi_wdata[3:0]`.

- **Counter Range Check:**  
   When the timer is enabled, `count` should always remain within the range `[reload_value, match_value]` to ensure it does not overflow or underflow unexpectedly.

- **Interrupt Assertion:**  
   When `count` reaches `match_value` and `interrupt_enable` is set, `interrupt` should assert on the next clock cycle.

- **Fault Flag Handling:**  
   If an AXI write is attempted to an invalid address (`axi_addr > ADDR_STATUS`), the `fault_flag` must be set to `1'b1`.

Each assertion must provide a detailed failure message, including the expected and actual values of the counter, relevant control signals, and AXI transactions for debugging purposes.

---

## Design Specifications

The `ttc_counter_lite` module is a lightweight timer/counter with configurable match and reload values. It supports AXI-based configuration and status monitoring. The module operates in both one-shot and interval mode, generating an interrupt when the counter reaches the match value.

**Module Name**:
`ttc_counter_lite`

### Inputs:
1. **`clk`** (1 bit): Clock signal for synchronous operation.
2. **`reset`** (1 bit): Active-high reset signal to initialize the timer.
3. **`axi_addr`** (4 bits): Address bus for AXI-Lite read/write operations.
4. **`axi_wdata`** (32 bits): Data bus for AXI-Lite write operations.
5. **`axi_write_en`** (1 bit): Write enable signal for AXI-Lite writes.
6. **`axi_read_en`** (1 bit): Read enable signal for AXI-Lite reads.

### Outputs:
1. **`axi_rdata`** (32 bits): Data bus for AXI-Lite read operations.
2. **`interrupt`** (1 bit): Interrupt signal, asserted when the counter matches the configured match value.
3. **`fault_flag`** Signal indicating invalid AXI operations, such as unsupported address accesses.
4. **`debug_flag[15:0]`** Debug output exposing internal states for real-time monitoring.

---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
