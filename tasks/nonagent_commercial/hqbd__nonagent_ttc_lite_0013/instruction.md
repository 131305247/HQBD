Create SystemVerilog Assertions to verify the correct behavior of the `ttc_counter_lite` module, ensuring all key registers and operations function as expected.

The properties should validate that the counter, match value, reload value, control flags, and interrupt mechanism behave correctly under all conditions. Assertions must be created to verify that after a reset, write, or increment operation, the assigned values do not interfere with the correct functioning of the module. The timer must correctly update, trigger interrupts, and respond to AXI transactions.

## **Expected Behavior**
Each assertion should validate the respective behavior of the timer registers, interrupt signals, and AXI read/write operations. In the event of a failure, the error message must include relevant details such as the counter value, match flag status, and control register settings for debugging purposes.

## **RTL Specification**
The `ttc_counter_lite` module implements a simple timer with configurable match and reload values, supporting an interval mode and an interrupt mechanism. It uses an AXI-compatible interface for control and status updates.

### **Module Name:** `ttc_counter_lite`

### **Ports**
| **Port Name**  | **Direction** | **Size**  | **Description**                     |
|----------------|---------------|-----------|-------------------------------------|
| `clk`          | Input         | 1 bit     | Clock signal                        |
| `reset`        | Input         | 1 bit     | Asynchronous reset, active high     |
| `axi_addr`     | Input         | 4 bits    | AXI address for register read/write |
| `axi_wdata`    | Input         | 32 bits   | AXI write data                      |
| `axi_write_en` | Input         | 1 bit     | AXI write enable                    |
| `axi_read_en`  | Input         | 1 bit     | AXI read enable                     |
| `axi_rdata`    | Output        | 32 bits   | AXI read data                       |
| `interrupt`    | Output        | 1 bit     | Interrupt signal                    |

### **Registers and Functionality**
- **`count`** (16-bit): Increments every clock cycle when enabled.
- **`match_value`** (16-bit): Defines the counter match condition.
- **`reload_value`** (16-bit): Reload value for interval mode.
- **`enable`** (1-bit): Enables or disables the counter.
- **`interval_mode`** (1-bit): Enables interval-based reset.
- **`interrupt_enable`** (1-bit): Enables interrupt generation.
- **`match_flag`** (1-bit): Indicates whether the counter has matched `match_value`.
- **Interrupt** is set when `match_flag` is asserted and `interrupt_enable` is high.

### **Assertions to Cover**
- **Reset Behavior:** Ensure all registers are reset to zero.
- **Counter Functionality:** Ensure the counter increments correctly and reloads in interval mode.
- **AXI Register Writes:** Ensure register values update correctly when written via AXI.
- **Match and Interrupt Behavior:** Please make sure the match flag and interrupt signal as expected.
- **AXI Read Consistency:** Ensure reads return the correct values.

---


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
