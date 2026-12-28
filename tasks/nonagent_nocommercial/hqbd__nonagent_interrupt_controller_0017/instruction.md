

Complete this Verilog RTL module implementing a Priority-Based Interrupt Controller with dynamic priority calculation, interrupt masking, and starvation detection. It efficiently manages multiple interrupt sources, handles resets, and detects errors, ensuring robust and prioritized interrupt handling.

### **Interrupt Controller Ports**

| **Port Name**           | **Direction** | **Width**       | **Description**                                                                 |
|--------------------------|---------------|-----------------|---------------------------------------------------------------------------------|
| `clk`                   | Input         | 1 bit           | Clock signal for the interrupt controller.                                      |
| `rst_n`                 | Input         | 1 bit           | Active-low reset signal.                                                       |
| `reset_interrupts`      | Input         | 1 bit           | Signal to reset all pending and serviced interrupts.                           |
| `interrupt_requests`    | Input         | 10 bits         | Signals from external sources indicating interrupt requests.                   |
| `interrupt_ack`         | Input         | 1 bit           | Acknowledgment signal from the system indicating an interrupt is serviced.     |
| `interrupt_trig`        | Input         | 1 bit           | Signal to trigger a new set ofinterrupt processing.                            |
| `interrupt_mask`        | Input         | 10 bits         | Mask for enabling or disabling specific interrupt lines.                       |
| `priority_override`     | Input         | 4 bits          | Override value for interrupt priority when enabled.                            |
| `override_interrupt_id` | Input         | 4 bits          | Index of the interrupt to apply the priority override.                         |
| `priority_override_en`  | Input         | 1 bit           | Signal to enable priority override for a specific interrupt.                   |
| `interrupt_id`          | Output        | 4 bits          | Index of the interrupt being serviced.                                         |
| `interrupt_valid`       | Output        | 1 bit           | Asserted when a valid interrupt is ready for servicing.                        |
| `interrupt_status`      | Output        | 10 bits         | Status of currently active interrupts.                                         |
| `missed_interrupts`     | Output        | 10 bits         | Tracks interrupts missed due to masking.                                       |
| `starvation_detected`   | Output        | 1 bit           | Indicates that a starvation condition has been detected.                       |

---

### **Register Summary Table**

| **Register Name**      | **Functionality**                                                                 |
|-------------------------|----------------------------------------------------------------------------------|
| `pending_interrupts`   | Holds the currently pending interrupts that are awaiting servicing.               |
| `wait_counters`        | Tracks the wait time for each interrupt to detect starvation conditions.          |
| `effective_priority`   | Computed priority for each interrupt considering both static and dynamic factors. |
| `interrupt_status`     | Reflects which interrupts are actively being serviced.                            |
| `missed_interrupts`    | Records interrupts that were not serviced due to masking.                        |

---

### **Key Features**

#### **Priority Management:**
- Prioritizes interrupts dynamically based on pre-defined priority levels and dynamic factors like starvation.
- Allows an optional override for specific interrupt priorities via `priority_override`.

#### **Starvation Detection:**
- Monitors and detects starvation conditions for interrupts that wait longer than a defined threshold.

#### **Interrupt Masking:**
- Supports masking of interrupts using the `interrupt_mask` input, enabling selective disabling of interrupts.

#### **Interrupt Handling:**
- Maintains and updates `pending_interrupts` and `interrupt_status` registers.
- Tracks missed interrupts when masked interrupts are triggered.

#### **Reset Behavior:**
- Resets all states, including pending interrupts, missed interrupts, and status, upon assertion of `reset_interrupts`.

#### **State Machine:**
The controller employs a state machine with the following states:
1. **IDLE:** Waits for pending interrupts.
2. **PRIORITY_CALC:** Calculates the effective priority of pending interrupts.
3. **SERVICE_PREP:** Prepares to service the selected interrupt.
4. **SERVICING:** Handles the active interrupt and monitors timeout.
5. **COMPLETION:** Clears the serviced interrupt and resets the status.
6. **ERROR:** Manages timeout or other error conditions.

---

### **Functional Description**

#### **Interrupt Arbitration:**
- Selects the highest-priority interrupt from the pending list using a combination of static priorities and starvation adjustments.

#### **Starvation Mitigation:**
- Boosts priority of interrupts that have waited longer than the threshold defined by `STARVATION_THRESHOLD`.

#### **Synchronization:**
- Ensures glitch-free operation with synchronized updates to `pending_interrupts` and `effective_priority`.

#### **Timeout Handling:**
- Detects and flags errors if an interrupt is not serviced within a predefined time limit.

---

// SystemVerilog RTL for a Priority-Based Interrupt Controller 

```sv
module interrupt_controller (
    input wire clk,
    input wire rst_n,
    input wire reset_interrupts,
    input wire [9:0] interrupt_requests,
    input wire interrupt_ack,
  	input wire interrupt_trig,
    input wire [9:0] interrupt_mask,
    input wire [3:0] priority_override,
    input wire [3:0] override_interrupt_id,
    input wire priority_override_en,
    output reg [3:0] interrupt_id,
    output reg interrupt_valid,
    output reg [9:0] interrupt_status,
    output reg [9:0] missed_interrupts,
    output reg starvation_detected
);

    parameter STARVATION_THRESHOLD = 5;

    localparam [2:0] 
        IDLE = 3'b000,
        PRIORITY_CALC = 3'b001,
        SERVICE_PREP = 3'b010,
        SERVICING = 3'b011,
        COMPLETION = 3'b100,
        ERROR = 3'b111;

    reg [2:0] current_state, next_state;
    reg [9:0] pending_interrupts;
    reg [3:0] wait_counters [0:9];
    reg [4:0] effective_priority [0:9];
    reg [9:0] active_mask;
    reg [3:0] service_timer;
    reg timeout_error;         
    reg [3:0] next_interrupt_id;
    reg [4:0] max_priority;

	
	// Insert the logic here



endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
