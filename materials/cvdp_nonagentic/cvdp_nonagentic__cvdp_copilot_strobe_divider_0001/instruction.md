The **Strobe Divider** module generates an output pulse (`Out_Valid`) based on a configurable input division ratio (`In_Ratio`). The module includes a latency feature (`Latency_g`) for flexible pipelining and uses the `Out_Ready` signal to synchronize output pulses. The design must handle edge cases such as `In_Ratio = 0`, support proper reset behavior, and ensure that `Out_Valid` behaves as expected during backpressure (`Out_Ready` deasserted). Below are the detailed requirements and partial RTL code to be completed.

---

### **Key Functionality:**

1. **Input Division Ratio**:
   - The `In_Ratio` input specifies the number of valid input pulses (`In_Valid`) required to generate one output pulse (`Out_Valid`).  
   - The input width is determined by `log2ceil(MaxRatio_g)`, where `MaxRatio_g` is the maximum division ratio the module can handle.  
   - When `In_Ratio = 0`, the module bypasses the division logic and generates an output pulse for every valid input pulse, irrespective of `Latency_g`.

2. **Latency Handling**:
   - The `Latency_g` parameter is limited to `0` or `1`:
     - `Latency_g = 0`: The output pulse is generated in the same cycle as the division condition is satisfied.
     - `Latency_g = 1`: The output pulse is delayed by one clock cycle.

3. **Output Readiness**:
   - The module uses a handshake mechanism to synchronize output pulses with the `Out_Ready` signal:
     - When `Out_Ready` is deasserted, the module maintains the `Out_Valid` signal high if it was already asserted.
     - New output pulses are generated only when `Out_Ready` is reasserted.

4. **Reset Behavior**:
   - When `Rst` is asserted (active HIGH), the counter (`r_Count`) and output register (`r_OutValid`) are reset to `0`. This ensures a clean state for the module after reset.

5. **Output Description**:
   - `Out_Valid` serves both as a valid indicator and as the actual output pulse. It is asserted when the division ratio condition is met or bypassed (`In_Ratio = 0`).

---

### **Inputs and Outputs**:

| **Inputs**                            | **Description**                                        |
|---------------------------------------|--------------------------------------------------------|
| `Clk`                                 | Clock signal (active on the rising edge).              |
| `Rst`                                 | Active HIGH synchronous reset. Resets the module.      |
| `In_Ratio [log2ceil(MaxRatio_g)-1:0]` | Division ratio input.                                  |
| `In_Valid`                            | Indicates the input pulse is valid.                    |
| `Out_Ready`                           | Indicates readiness for the next output pulse.         |

| **Outputs**                           | **Description**                                        |
|---------------------------------------|--------------------------------------------------------|
| `Out_Valid`                           | Indicates the output pulse is valid and ready.         |

---

### **Example Cases**:

| **Inputs**                                    | **Outputs**                           |
|-----------------------------------------------|---------------------------------------|
| `In_Ratio = 4, In_Valid = 1`                  | `Out_Valid = 1` after 4 pulses.       |
| `In_Ratio = 0, In_Valid = 1, Latency_g = 0`   | `Out_Valid = 1` immediately.          |
| `In_Ratio = 0, In_Valid = 1, Latency_g = 1`   | `Out_Valid = 1` delayed by one cycle. |
| `Out_Ready = 0`                               | `Out_Valid` remains high.             |
| `Rst = 1`                                     | Outputs reset to 0.                   |

---

### **Module Requirements**:

1. **Counter Logic**:
   - Increment a counter (`r_Count`) on every valid input pulse (`In_Valid`).
   - Reset the counter when it reaches the division ratio (`In_Ratio`) or when `In_Ratio = 0`.

2. **Output Pulse Generation**:
   - Assert `Out_Valid` when the counter satisfies the division ratio or when `In_Ratio = 0`.
   - Maintain `Out_Valid` when `Out_Ready` is deasserted.
   - Deassert `Out_Valid` after the pulse is consumed (`Out_Ready` asserted).

3. **Latency Handling**:
   - For `Latency_g = 0`, output pulses are generated immediately.
   - For `Latency_g = 1`, output pulses are delayed by one clock cycle.

4. **Reset Behavior**:
   - Reset the counter (`r_Count`) and output register (`r_OutValid`) to `0` when `Rst` is asserted.

---

### **Partial RTL Code**:

Below is the partial implementation of the `strobe_divider` module. Complete the missing logic for counter updates, output pulse generation, and latency handling as specified.

```verilog
module strobe_divider #(
    parameter MaxRatio_g = 10, // Maximum division ratio (positive integer)
    parameter Latency_g  = 1   // Latency: 0 or 1
)(
    input  wire                              Clk,        // Clock input
    input  wire                              Rst,        // Synchronous reset (active high)
    input  wire [log2ceil(MaxRatio_g)-1:0]   In_Ratio,   // Division ratio input
    input  wire                              In_Valid,   // Input pulse valid
    output reg                               Out_Valid,  // Output pulse valid
    input  wire                              Out_Ready   // Output ready signal
);

    // Function to calculate the ceiling of log2
    function integer log2ceil;
        input integer value;
        integer i;
        begin
            log2ceil = 1;
            for (i = 0; (2 ** i) < value; i = i + 1)
                log2ceil = i + 1;
        end
    endfunction

    // Internal state registers
    reg [log2ceil(MaxRatio_g)-1:0] r_Count, r_next_Count; // Counter register
    reg                            r_OutValid, r_next_OutValid; // Registered OutValid signal
    reg                            OutValid_v; // Intermediate OutValid for latency

    // --------------------------------------------------------
    // Combinational Logic
    // --------------------------------------------------------
    always @* begin
        // Hold current state as default
        r_next_Count    = r_Count;
        r_next_OutValid = r_OutValid;

        // Counter logic for division ratio
        // Insert code here

        // Latency handling
        // Insert code here

        // Output ready handshake
        // Insert code here

        // Output assignment
        Out_Valid = OutValid_v;
    end

    // --------------------------------------------------------
    // Sequential Logic
    // --------------------------------------------------------
    always @(posedge Clk) begin
        if (Rst) begin
            // Insert code here
        end else begin
            // Insert code here
        end
    end

endmodule
```

---

### **Instructions**:

1. **Complete the Counter Logic**:
   - Implement the logic to reset or increment the counter (`r_Count`) based on the division ratio (`In_Ratio`) and input pulses (`In_Valid`).
   - Ensure the counter handles the edge case when `In_Ratio = 0`.

2. **Complete the Output Pulse Logic**:
   - Implement the logic to assert `Out_Valid` when the division ratio condition is met or bypassed.
   - Ensure the module correctly handles `Out_Ready` deassertion and maintains `Out_Valid` until the pulse is consumed.

3. **Implement Latency Handling**:
   - For `Latency_g = 0`, pass the next state of `Out_Valid` directly.
   - For `Latency_g = 1`, delay the output pulse by one clock cycle.

4. **Ensure Proper Reset Behavior**:
   - Reset all internal states to `0` when `Rst` is asserted.

---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
