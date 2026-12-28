Complete the provided SystemVerilog module `ahb_clock_counter` with the following specifications:

#### Completion Requirements

1. **Module Overview**:
    - Implement a counter that can be controlled using an AHB-lite interface.
    - The counter has start, stop, and overflow functionalities.
    - A maximum count value can be set to define the limit for an overflow condition.

2. **Memory-Mapped Interface**:
    - AHB interface handles both read and write operations for the following addresses:
        - `ADDR_START` (0x00): Write `1` to start or resume the counter.
        - `ADDR_STOP` (0x04): Write `1` to stop the counter.
        - `ADDR_COUNTER` (0x08): Read the current counter value.
        - `ADDR_OVERFLOW` (0x0C): Read the overflow flag.
        - `ADDR_MAXCNT` (0x10): Write to configure the maximum count value before overflow.
    - All `ADDR_*` addresses use the same bit-width as `DATA_WIDTH`.

3. **Counter Behavior**:
    - **Reset Condition (`HRESETn`)**:
        - Reset all outputs and internal states, including the counter value and overflow flag, to zero.
        - The reset is asynchronous to the `HCLK` clock.
    - **Start/Resume Functionality (`ADDR_START`)**:
        - Enables the counter to start or resume counting from its current value.
    - **Stop Functionality (`ADDR_STOP`)**:
        - Disables the counter, halting the count while retaining the current counter value and overflow flag.
    - **Overflow Handling**:
        - When the counter value reaches the maximum count value, set an overflow flag.
        - The overflow flag remains set until the module is reset (`HRESETn`).

4. **Input/Output Ports**:
    - Input ports:
        - `HCLK`: AHB clock signal.
        - `HRESETn`: Active-low reset signal.
        - `HSEL`: AHB select signal for module access.
        - `HADDR`: AHB address bus.
        - `HWRITE`: AHB write-enable signal.
        - `HWDATA`: AHB write data bus.
        - `HREADY`: AHB ready signal.
    - Output ports:
        - `HRDATA`: AHB read data, reflecting counter state, overflow flag, or configuration values.
        - `HRESP`: AHB response (always `0` for OKAY response).
        - `COUNTER`: The current value of the counter.

5. **Parameters**:
    - `ADDR_WIDTH`: Specifies the width of the AHB address bus. This defines the number of addressable memory locations.
    - `DATA_WIDTH`: Specifies the width of the AHB data bus. This defines the size of data that can be read or written in one transaction.

6. **Implementation Guidelines**:
    - Use synchronous logic for counter operations and register updates.
    - Use combinational logic for read operations (`HRDATA`).
    - Ensure `HRESP` always indicates an OKAY response.
    - Internal signals and registers (e.g., for tracking overflow, enable, or maximum count) should be defined and named as necessary by the developer.
    - Ensure modularity and allow flexibility in the naming and implementation of internal logic.

#### Provided Code Snippet

```sv
module ahb_clock_counter #(
    parameter ADDR_WIDTH = 32, // Width of the address bus
    parameter DATA_WIDTH = 32  // Width of the data bus
)(
    input wire HCLK,                       // AHB Clock
    input wire HRESETn,                    // AHB Reset (Active Low)
    input wire HSEL,                       // AHB Select
    input wire [ADDR_WIDTH-1:0] HADDR,     // AHB Address
    input wire HWRITE,                     // AHB Write Enable
    input wire [DATA_WIDTH-1:0] HWDATA,    // AHB Write Data
    input wire HREADY,                     // AHB Ready Signal
    output reg [DATA_WIDTH-1:0] HRDATA,    // AHB Read Data
    output reg HRESP,                      // AHB Response
    output reg [DATA_WIDTH-1:0] COUNTER    // Counter Output
);

endmodule : ahb_clock_counter

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
