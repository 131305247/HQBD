Modify the `cvdp_copilot_apb_gpio` module to include the following enhancements:

1. **Bidirectional GPIO Support**:
   - Add a direction control register to dynamically configure each GPIO pin as input or output during runtime.
   - Ensure that the design supports safe transitions between input and output configurations.

2. **Power Management Implementation**:
   - Extend the `Power Management Register` (`0x20`) functionality:
     - **Bit[0]**: Global power-down (`1`: Power down all GPIOs, `0`: Normal operation).
   - Reserved bits (from `bit[1]` to `bit[31]`) must be ignored in operations but written as `0`.

3. **Software-Controlled Reset for Interrupts**:
   - Add support for clearing all active GPIO interrupts via the `Interrupt Reset Register` (`0x24`):
     - **Bits[GPIO_WIDTH-1:0]**: Writing `1` clears the corresponding interrupt.
     - **Bits[31:GPIO_WIDTH]**: Reserved (must be written as `0`).
   - Ensure the design supports edge-sensitive and level-sensitive interrupt configurations, with polarity control.

These modifications should integrate seamlessly with the existing APB protocol interface and ensure backward compatibility with the original functionality.

---

### **APB Protocol Context**
The module interfaces with the Advanced Peripheral Bus (APB) protocol:
1. **Setup Phase**: Signals are prepared for data transfer.
2. **Access Phase**: Data is read or written when `penable` is asserted.
   - **Assumptions**:
     - `pready` is always high (no wait states).
     - `pslverr` is always low (error-free operations).

---

### **Updated Module Specifications**
- **Module Name**: `cvdp_copilot_apb_gpio`
- **Language**: Verilog

#### **New Registers**
| **Register Address** | **Name**                | **Purpose**                                                                              | **Bitfield**                                                                                                                                                        |
|----------------------|-------------------------|------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `0x1C`               | Direction Control       | Configures each GPIO pin as input or output.                                             | **Bits[GPIO_WIDTH-1:0]**: Direction control for each GPIO pin (`0`: Input, `1`: Output).<br>**Bits[31:GPIO_WIDTH]**: Reserved (Must be written as `0`).             |
| `0x20`               | Power Management        | Manages global power-down for GPIO pins.                                                 | **Bit[0]**: Global power-down (`0`: Normal operation, `1`: Power down all GPIO pins).<br>**Bits[31:1]**: Reserved (Must be written as `0`).                         |
| `0x24`               | Interrupt Reset         | Provides a mechanism to reset all active GPIO interrupts.                                | **Bits[GPIO_WIDTH-1:0]**: Interrupt reset for each GPIO pin (Write `1` to clear, `0` for no effect).<br>**Bits[31:GPIO_WIDTH]**: Reserved (Must be written as `0`). |

---

### **Updated Input/Output Interfaces**
- **Inputs**:
  1. `pclk`: Clock signal driving the module.
  2. `preset_n`: Active-low reset signal.
  3. `psel`: Select the signal to enable APB transactions.
  4. `paddr[7:2]`: Address bus for register selection.
  5. `penable`: Indicates the execution phase of an APB transaction.
  6. `pwrite`: Determines whether the APB operation is read (`0`) or write (`1`).
  7. `pwdata[31:0]`: Write data bus for APB transactions.
  8. `gpio[GPIO_WIDTH-1:0]`: Bidirectional GPIO pins.

- **Outputs**:
  1. `prdata[31:0]`: Read data bus for APB transactions.
  2. `pready`: Always high, indicating readiness for new transactions.
  3. `pslverr`: Always low, indicating error-free transactions.
  4. `gpio_int[GPIO_WIDTH-1:0]`: Individual GPIO interrupt signals.
  5. `comb_int`: Combined interrupt signal for all GPIO pins.

---

### **Behavioral Updates**
1. **Bidirectional GPIOs**:
   - Configure each GPIO pin dynamically using the `Direction Control Register` (`0x1C`).
   - Synchronize updates to the `gpio_dir` register with the APB clock (`pclk`).

2. **Power Management**:
   - Use the `Power Management Register` (`0x20`) to enable global power-down functionality.
   - Reserved bits are ignored during operations but must be written as `0`.

3. **Interrupt Management**:
   - Support edge-sensitive and level-sensitive interrupt configurations with polarity control.
   - Add functionality to reset interrupts selectively using the `Interrupt Reset Register` (`0x24`).

---

### **Functional and Timing Constraints**
- Maintain a single clock cycle latency for APB read/write operations.
- Ensure reset (`preset_n`) initializes all new registers to default values.

---

### **Edge Case Handling**
- Undefined APB address accesses should default to no operation (`prdata = 0`).
- Simultaneous writes to new and existing registers must maintain consistent behavior.

---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
