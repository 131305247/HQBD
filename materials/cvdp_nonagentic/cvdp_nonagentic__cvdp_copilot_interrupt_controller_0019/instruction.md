Complete this SystemVerilog RTL module ``interrupt_controller_apb`` that implements a **Priority-Based Interrupt Controller** with an **APB (Advanced Peripheral Bus) Interface**, designed to access internal registers such as `priority_map`, `interrupt_mask`, and `vector_table`. It also provides read-only access to registers such as `pending_interrupts` and `current_interrupt_synced`.

---
### **Interrupt Controller Ports**
| **Port Name**               | **Direction** | **Width**                          | **Description**                                               |
|-----------------------------|---------------|-------------------------------------|---------------------------------------------------------------|
| `clk`                       | Input         | 1 bit                              | Clock signal for the interrupt controller.                   |
| `rst_n`                     | Input         | 1 bit                              | Active-low reset signal.                                      |
| `interrupt_requests`        | Input         | `NUM_INTERRUPTS`                   | Interrupt request signals from external sources.             |
| `interrupt_service`         | Output        | `NUM_INTERRUPTS`                   | Signals to indicate which interrupt is being serviced.       |
| `cpu_interrupt`             | Output        | 1 bit                              | Asserted when an interrupt is ready to be serviced by the CPU.|
| `cpu_ack`                   | Input         | 1 bit                              | Acknowledgment signal from the CPU to clear the interrupt.   |
| `interrupt_idx`             | Output        | `$clog2(NUM_INTERRUPTS)`           | Index of the current interrupt being serviced.               |
| `interrupt_vector`          | Output        | `ADDR_WIDTH`                       | Vector address of the interrupt currently being serviced.    |

### **APB Interface Ports**
| **Port Name**               | **Direction** | **Width**                          | **Description**                                               |
|-----------------------------|---------------|-------------------------------------|---------------------------------------------------------------|
| `pclk`                      | Input         | 1 bit                              | APB clock signal.                                             |
| `presetn`                   | Input         | 1 bit                              | APB active-low reset signal.                                  |
| `psel`                      | Input         | 1 bit                              | APB peripheral select signal.                                 |
| `penable`                   | Input         | 1 bit                              | APB enable signal.                                            |
| `pwrite`                    | Input         | 1 bit                              | APB write signal (1 for write, 0 for read).                  |
| `paddr`                     | Input         | `ADDR_WIDTH`                       | APB address for register access.                             |
| `pwdata`                    | Input         | 32 bits                            | APB data bus for write operations.                           |
| `prdata`                    | Output        | 32 bits                            | APB data bus for read operations.                            |
| `pready`                    | Output        | 1 bit                              | APB ready signal to indicate operation completion.           |


### APB Protocol

1. **Address Decoding**:
   - The `paddr` signal selects which register to access.
   - Register definitions (`REG_PRIORITY_MAP`, `REG_INTERRUPT_MASK`, etc.) map to specific address ranges.

2. **Write Transactions**:
   - When `psel`, `penable`, and `pwrite` are asserted, the controller writes `pwdata` to the selected register (`paddr`).
   - Examples:
     - Writing to `REG_PRIORITY_MAP` updates the priority of an interrupt.
     - Writing to `REG_INTERRUPT_MASK` enables or disables specific interrupts.

3. **Read Transactions**:
   - When `psel`, `penable`, and `~pwrite` are asserted, the controller outputs the value of the selected register on `prdata`.
   - Examples:
     - Reading `REG_PENDING` returns the current pending interrupts.
     - Reading `REG_CURRENT_INT` returns the index of the currently serviced interrupt.

### APB `READY` Behavior

1. **Idle State**:
   - When no valid transaction is ongoing (`~psel` or `~penable`), `pready` is de-asserted (`0`).

2. **Transaction Completion**:
   - During valid APB read or write transactions:
   - `pready` is asserted (`1`) in the same cycle to indicate immediate readiness.
   - This design assumes no wait states (single-cycle access).

3. **Invalid Address Handling**:
   - If `paddr` does not correspond to a valid register, the design does not explicitly handle invalid accesses. Adding an error flag or ignoring invalid accesses is a potential enhancement.

---

### Register Summary Table

| **Register Name**        | **Address (Hex)** | **Reset Value**   | **Description**                                                                 |
|---------------------------|-------------------|-------------------|---------------------------------------------------------------------------------|
| **REG_PRIORITY_MAP**      | `0x0`             | Sequential values (`0, 1, 2...`) | Defines the priority of each interrupt. **Bits [7:0]:** Index of the interrupt to configure. **Bits [31:8]:** Priority value to assign.|
| **REG_INTERRUPT_MASK**    | `0x1`             | All bits set (`1`) | Controls whether interrupts are enabled (`1`) or disabled (`0`).              |
| **REG_VECTOR_TABLE**      | `0x2`             | Sequential values (`0x0, 0x4...`) | Maps interrupt indices to vector addresses provided to the CPU, **Bits [7:0]:** Index of the interrupt to configure. **Bits [31:8]:** value to assign.               |
| **REG_PENDING**           | `0x3`             | All bits cleared (`0`) | Read-only register showing which interrupts are currently pending.            |
| **REG_CURRENT_INT**           | `0x4`             | Invalid index (`-1` or all `1`s) | Read-only register holding the index of the interrupt currently being serviced.|

---

The design should Implement the following features:

### Key Features
- **Priority Management**:
  - Module should support prioritized interrupt handling using a configurable `priority_map`.

- **Synchronization**:
  - Module should ensure glitch-free operation with synchronized interrupt requests and selected interrupt indices.

- **Interrupt Masking**:
  - Module should dynamically enable or disable interrupts using the `interrupt_mask` register.

- **Interrupt Vector Table**:
  - Module should provide a configurable `vector_table` to map interrupt indices to CPU vector addresses.

- **APB Interface**:
  - Module should be compatible with the APB protocol, supporting read/write operations for control and status registers.

- **Interrupt Handling**:
  - Module should track pending interrupts and manages CPU acknowledgment to clear serviced interrupts.

---

### Functional Description
1. **Interrupt Arbitration**:
   - Module should select the highest-priority pending interrupt from the `pending_interrupts` register.

2. **APB Interface**:
   - Module should support dynamic configuration of interrupt priorities, masking, and vectors.

3. **Reset Behavior**:
   - Active-low Reset Initializes masks, priorities, and vector table entries on reset.

4. **Interrupt Synchronization**:
   - Module should ensure proper synchronization of interrupt signals and selected indices.

---
### Default States and Initialization

1. **Reset Behavior**:
   - When `presetn` is de-asserted (`0`):
     - All internal registers (e.g., `prdata`, `priority_map`, `interrupt_mask`) are reset to their default values.
     - The `pready` signal is de-asserted (`0`).

2. **Default Values**:
   - `priority_map`: Initialized sequentially (e.g., Interrupt 0 = Priority 0, Interrupt 1 = Priority 1, etc.).
   - `interrupt_mask`: All interrupts enabled (`1` for each bit).
   - `vector_table`: Initialized to consecutive addresses (e.g., Interrupt 0 = `0x0`, Interrupt 1 = `0x4`, etc.).
   - `prdata`: Defaults to `0` on reset.
   - `pready`: Defaults to `0` on reset.

---

```sv
// SystemVerilog RTL for a Priority-Based Interrupt Controller with APB Interface

module interrupt_controller_apb #(
    parameter NUM_INTERRUPTS = 4,
    parameter ADDR_WIDTH = 8
    )
    (
    input  logic                      clk,
    input  logic                      rst_n,
    input  logic [NUM_INTERRUPTS-1:0] interrupt_requests,
    output logic [NUM_INTERRUPTS-1:0] interrupt_service,
    output logic                      cpu_interrupt,
    input  logic                      cpu_ack,
    output  logic [$clog2(NUM_INTERRUPTS)-1:0] interrupt_idx,
    output logic [ADDR_WIDTH-1:0]     interrupt_vector,
    
    // APB Interface Signals
    input  logic                      pclk,
    input  logic                      presetn,
    input  logic                      psel,
    input  logic                      penable,
    input  logic                      pwrite,
    input  logic [ADDR_WIDTH-1:0]     paddr,
    input  logic [31:0]               pwdata,
    output logic [31:0]               prdata,
    output logic                      pready
);

    logic [NUM_INTERRUPTS-1:0] interrupt_mask;
    logic servicing;
    logic [NUM_INTERRUPTS-1:0] pending_interrupts;

    // Insert the logic here


endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
