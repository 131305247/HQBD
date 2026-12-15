Can you add immediate assertion in the RTL design of the `FILO_RTL` module to ensure its correct functionality during simulation? The assertion should cover key aspects of the `FILO` (First-In-Last-Out) stack operation, ensuring that the stack pointer remains within bounds, push and pop operations occur under valid conditions, and the full/empty flags are correctly asserted.

___
### Key Assertion
**1. Stack Pointer Validity**
  - Condition:
    - The top pointer must always remain within the valid range  `FILO_DEPTH`.
    - If top exceeds `FILO_DEPTH` or becomes negative, an assertion should trigger an error message.

  - Assertion Implementation:
    - Check top value during every clock cycle.

  - Error Message:
    - Display current top pointer value and simulation time when the assertion fails.

##
### Implementation Requirements

**1. Placement**
  - Assertions must be placed inside the RTL module (`FILO_RTL`) to ensure violations are detected in real-time during simulation.

**2. Immediate Assertions**
  - Use `assert()` inside `always` blocks to check for invalid conditions at every clock cycle.

**3. Failure Handling**
  - If an assertion fails, the simulation should:
    - Display debug information using `$display()`, including `$time`.
    - Provide a clear error message to help identify the issue.
___
### Interface

**Parameters**
  - `DATA_WIDTH`: Defines the width of the data stored in the FILO stack (`Default: 8`).
  - `FILO_DEPTH`: Defines the depth of the FILO stack, determining how many elements it can hold (`Default: 16`).

**Inputs:**
  - `clk(1-bit)`: This signal drives the FILO operation. All operations (push, pop) happen on the rising edge of the clock.
  - `reset(1-bit)`: Resets the FILO stack, clearing all stored data and setting the top pointer to 0. 
  - `push(1-bit)`: When high (1), a new data value (`data_in`) is pushed onto the FILO stack.
  - `pop(1-bit)`: When high (1), the last stored value is popped from the FILO stack.
  - `data_in [DATA_WIDTH-1:0]`: Data to be pushed into the FILO stack.

**Outputs:**
  - `data_out [DATA_WIDTH-1:0]`: Data popped from the FILO stack.
  - `full(1-bit)`: Indicates if the FILO is full.
  - `empty(1-bit)`: Indicates if the FILO is empty.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
