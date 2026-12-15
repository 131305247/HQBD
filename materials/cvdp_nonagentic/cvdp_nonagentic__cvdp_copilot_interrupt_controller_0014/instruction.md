Complete the provided SystemVerilog code for the `interrupt_controller` module, which supports Interrupt Prioritization Mechanism, Interrupt Masking, Interrupt Vector Table.

### Ports

Port Name | Direction | Width | Description
-- | -- | -- | --
`clk `| input | 1 | Clock signal
`rst_n `| input | 1 | Active-low reset signal
`interrupt_requests `| input | NUM_INTERRUPTS | Active interrupt requests from various sources
`interrupt_service `| output | NUM_INTERRUPTS | Indicates which interrupts are currently being serviced
`cpu_interrupt `| output | 1 | Indicates to the CPU that an interrupt needs servicing
`cpu_ack `| input | 1 | Acknowledgment from the CPU that an interrupt has been serviced
`interrupt_idx`| output | $clog2(NUM_INTERRUPTS) | Index of the interrupt currently being serviced
`interrupt_vector `| output | ADDR_WIDTH | Vector associated with the interrupt being serviced
`priority_map_value `| input | NUM_INTERRUPTS x NUM_INTERRUPTS | New priority map values for updating the internal priority map
`priority_map_update `| input | 1 | Signal to indicate update to the priority map
`vector_table_value `| input | NUM_INTERRUPTS x ADDR_WIDTH | New vector table values for updating the internal vector table
`vector_table_update `| input | 1 | Signal to indicate update to the vector table
`interrupt_mask_value `| input | NUM_INTERRUPTS | New interrupt mask values for updating the internal interrupt mask
`interrupt_mask_update `| input | 1 | Signal to indicate update to the interrupt mask

The module should have the following features:

### Features:
1. **Priority-Based Selection**:
   - Interrupts are prioritized based on a `priority_map`. The interrupt with the lowest value in the priority map is selected as the highest priority.

2. **Interrupt Masking**:
   - Individual interrupts can be masked using `interrupt_mask_value`. A masked interrupt will not be serviced.

3. **Interrupt Vectoring**:
   - Each interrupt has an associated vector stored in the `vector_table`, which is output to the CPU to indicate the interrupt to service.

4. **Interrupt Index**:
   - Provides a direct index (`interrupt_idx`) of the currently serviced interrupt.

5. **Synchronization**:
   - Synchronizes the interrupt requests and the current interrupt to mitigate timing issues.

6. **Dynamic Updates**:
   - Supports dynamic updates to the priority map, interrupt vector table, and interrupt mask.

7. **CPU Interaction**:
   - Signals the CPU when an interrupt needs to be serviced (`cpu_interrupt`).
   - Acknowledges the CPU's service completion (`cpu_ack`).

### Key Components:
- **Pending Interrupts**:
  - Design should track which interrupts are pending and waiting to be serviced.
  
- **Priority Evaluation**:
  - Design should evaluate all pending interrupts and selects the highest priority interrupt that is not masked.

- **Servicing Logic**:
  - Design should ensure only one interrupt is serviced at a time and sets up the `interrupt_vector` for the CPU.

- **Register Initialization**:
  - Design should Initialize the priority map and vector table during reset, providing a default configuration.

### Code Behavior:
1. **Reset**:
   - Initializes all registers and internal state.
   - Default priority map assigns priorities sequentially.
   - Default vector table assigns vectors as multiples of 4.

2. **Interrupt Handling**:
   - On each clock cycle, evaluates all pending interrupts to find the highest priority one that is not masked.
   - If an interrupt is identified and not currently being serviced, notifies the CPU via `cpu_interrupt`.

3. **CPU Acknowledgment**:
   - When the CPU acknowledges the interrupt, the controller clears the corresponding service signals and prepares for the next interrupt.

4. **Dynamic Updates**:
   - Updates the priority map, vector table, and mask based on the respective update signals and values.


```sv
module interrupt_controller 
#(
    parameter NUM_INTERRUPTS = 4, 
    parameter ADDR_WIDTH = 8)
(
    input  logic                      clk,
    input  logic                      rst_n,
    input  logic [NUM_INTERRUPTS-1:0] interrupt_requests,
    output logic [NUM_INTERRUPTS-1:0] interrupt_service,
    output logic                      cpu_interrupt,
    input  logic                      cpu_ack,
    output logic [ADDR_WIDTH-1:0]     interrupt_vector,
    input  logic [NUM_INTERRUPTS-1:0] priority_map_value [NUM_INTERRUPTS-1:0],
    input  logic                      priority_map_update,
    input  logic [ADDR_WIDTH-1:0]     vector_table_value [NUM_INTERRUPTS-1:0],
    input  logic                      vector_table_update,
    input  logic [NUM_INTERRUPTS-1:0] interrupt_mask_value,
    input  logic                      interrupt_mask_update
);

    logic [NUM_INTERRUPTS-1:0] priority_mask;
    logic [NUM_INTERRUPTS-1:0] pending_interrupts;
    logic [NUM_INTERRUPTS-1:0] interrupt_mask;

    // Insert the logic here

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
