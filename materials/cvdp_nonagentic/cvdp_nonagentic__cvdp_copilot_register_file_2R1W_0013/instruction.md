Complete the SystemVerilog code to create a **clock-gated register file** as a new standalone RTL module. The primary module, `cvdp_copilot_register_file_2R1W`, contains a **2-read, 1-write memory array** and supports **read, write, and collision detection** with an active-low asynchronous reset signal (`resetn`). The clock signal for the module should be gated internally using **custom clock gating logic** for optimal power efficiency.

The design requirements include **custom clock gating logic**, register initialization, validity tracking, read/write functionality, and collision detection logic.

---

### **Instructions**

1. **Clock Gating Logic**:
   - Implement a custom clock gating mechanism inside the module. The gated clock (`gated_clk`) should activate only when any of the enable signals (`wen1`, `ren1`, `ren2`) are asserted. 
   - Use an **enable latch** to store the state of the enable signal (`clk_en`) and gate the clock signal (`clk`) accordingly.

2. **Core Register File Features**:
   - Implement memory read and write operations, ensuring proper handling of asynchronous reset (`resetn`) to zero-initialize all memory entries.
   - Use the following inputs for functionality:
     - Write address (`wad1`), read addresses (`rad1`, `rad2`), and data input (`din`).
     - Control signals for write enable (`wen1`) and read enable (`ren1`, `ren2`).

3. **Register Initialization and Validity Tracking**:
   - Implement a **validity tracking mechanism** using a bit array (`rf_valid`) to determine whether a register entry contains valid data.
   - Reset the `rf_valid` array and all memory contents on `resetn` de-assertion. Update the validity array during write operations.

4. **Collision Detection Logic**:
   - Implement collision detection to handle the following scenarios:
     - Both read ports (`ren1` and `ren2`) target the same address (`rad1 == rad2`).
     - A write operation conflicts with either read port (`wad1 == rad1` or `wad1 == rad2`).
   - The collision flag (`collision`) should be set high if any of these conditions are met.

5. **Output Signals**:
   - Provide output data (`dout1`, `dout2`) from the register file based on the read addresses. Outputs should default to zero when the corresponding read enable signal is low, the entry is invalid, or the reset signal is active.

---

### **Code Skeleton**

Below is the code skeleton for the `cvdp_copilot_register_file_2R1W` module. Replace the placeholders (`// Insert code here for ...`) with the missing logic.

```verilog
module cvdp_copilot_register_file_2R1W #(
    parameter DATA_WIDTH = 32  // Configurable data width
) (
    // Inputs
    input  logic [DATA_WIDTH-1:0] din,    // Input data
    input  logic [4:0] wad1,              // Write address
    input  logic [4:0] rad1,              // Read address 1
    input  logic [4:0] rad2,              // Read address 2
    input  logic wen1,                    // Write-enable signal
    input  logic ren1,                    // Read-enable signal 1
    input  logic ren2,                    // Read-enable signal 2
    input  logic clk,                     // Clock signal
    input  logic resetn,                  // Active-low reset

    // Outputs
    output logic [DATA_WIDTH-1:0] dout1,   // Output data 1
    output logic [DATA_WIDTH-1:0] dout2,   // Output data 2
    output logic collision                 // Collision flag
);

    // -------------------------------
    // Internal Registers and Wires
    // -------------------------------

    // Register file memory with 32 entries of DATA_WIDTH-bit words
    logic [DATA_WIDTH-1:0] rf_mem [0:31];
    logic [31:0] rf_valid;                   // Validity of each register entry
    integer i;

    // Clock Gating Enable Signal: High when any read or write operation is active
    wire clk_en = wen1 | ren1 | ren2;

    // Custom Clock Gating Logic
    logic gated_clk;    // Gated clock output
    logic en_latch;     // Enable latch

    // Insert code here for the Enable latch generation logic

    // Insert code here for the Gated clock output logic

    // -------------------------------
    // Register File Operations
    // -------------------------------

    // Reset and Write Operation Logic with Gated Clock
    always_ff @(posedge gated_clk or negedge resetn) begin
        if (!resetn) begin
            // Insert code here for memory initialization on reset
            rf_valid <= 0;  // Mark all entries as invalid
        end 
        else if (wen1) begin
            // Insert code here for write operation and validity update
        end
    end

    // Read Data Output Logic for Port 1 with Gated Clock
    always_ff @(posedge gated_clk or negedge resetn) begin
        if (!resetn) begin
            dout1 <= 0;
        end 
        else if (ren1) begin
            // Insert code here for a conditional read operation on port 1
        end 
        else begin
            dout1 <= 0;
        end
    end

    // Read Data Output Logic for Port 2 with Gated Clock
    always_ff @(posedge gated_clk or negedge resetn) begin
        if (!resetn) begin
            dout2 <= 0;
        end 
        else if (ren2) begin
            dout2 <= rf_valid[rad2] ? rf_mem[rad2] : 0;  // Output data if valid
        end 
        else begin
            dout2 <= 0;
        end
    end

    // -------------------------------
    // Collision Detection Logic
    // -------------------------------

    // Collision Flag Logic with Original Clock (non-gated)
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            collision <= 0;
        end 
        else begin
            // Insert code here for collision detection logic
        end
    end

endmodule
```
---

### Example Test Cases

| clk | wen1 | ren1 | ren2 | clk_en | wad1 | rad1 | rad2 | gated_clk | Collision |
|-----|------|------|------|--------|------|------|------|-----------|-----------|
| 1   | 1    | 1    | 1    | 1      | 5    | 5    | 5    | 1         | 1         |
| 0   | 0    | 1    | 1    | 1      | X    | 6    | 6    | 0         | 1         |
| 1   | 1    | 1    | 0    | 1      | 7    | 7    | X    | 1         | 1         |
| 0   | 0    | 0    | 0    | 0      | X    | X    | X    | 0         | 0         |

**Explanation**:
- **Case 1**: Collision occurs with both reads and writes targeting the same address.
- **Case 2**: No `gated_clk` despite `clk_en` being high due to inactive `clk`.
- **Case 3**: Read/write collision activates `gated_clk` and sets `collision` high.
- **Case 4**: No activity disables clock gating.
---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
