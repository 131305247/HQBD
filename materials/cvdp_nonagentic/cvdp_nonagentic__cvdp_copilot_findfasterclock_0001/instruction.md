The `FindFasterClock` module compares the frequencies of two clock signals, `clk_A` and `clk_B`, by measuring their periods using counters and FSMs. It determines which clock toggles faster (`A_faster_than_B`) and asserts a `valid` signal once both clock periods are successfully measured. However, the current implementation is incomplete, and your task is to complete the RTL code to ensure it meets the design specifications.

---

### **Design Specifications**

#### **Inputs**
- **clk_A**: Clock input A (1-bit).
- **clk_B**: Clock input B (1-bit).
- **rst_n**: Active-low asynchronous reset (1-bit).

#### **Outputs**
- **A_faster_than_B**: Indicates if `clk_A` is faster than `clk_B` (1-bit).
- **valid**: Indicates when the comparison result is ready (1-bit).

---

### **Functional Description**

1. **Measurement Logic**:
   - The period of `clk_A` is calculated as the number of `clk_B` pulses during one cycle of `clk_A` (`periodA`).
   - Similarly, the period of `clk_B` is calculated as the number of `clk_A` pulses during one cycle of `clk_B` (`periodB`).

2. **FSM Transitions**:
   - Both FSMs (`stateA` and `stateB`) transition through the following states:
     - `IDLE`: Initialize counters and start measurement.
     - `COUNT`: Measure the period by incrementing counters.
     - `DONE`: Finalize the period measurement and hold the result.

3. **Comparison Logic**:
   - If `periodB > periodA`, `A_faster_than_B` is set to `1` (indicating `clk_A` is faster).
   - Otherwise, `A_faster_than_B` is set to `0`.

4. **Validation**:
   - The `valid` signal is asserted only when both `clk_A` and `clk_B` periods are successfully measured (`done_A && done_B`).

5. **Reset Behavior**:
   - All signals must be cleared when `rst_n` is asserted low.

---

### **Code Completion Steps**

The provided RTL code has the following missing components:

1. **FSM Transitions**:
   - Complete the `IDLE`, `COUNT`, and `DONE` states for both `clk_A` and `clk_B` FSMs to handle the measurement process.

2. **Counter Increment Logic**:
   - Implement the logic to increment `b_count` and `a_count` during the `COUNT` states.

3. **Output Logic**:
   - Define the conditions to set `A_faster_than_B` and assert the `valid` signal based on `periodA` and `periodB`.

---

### **Partial RTL Code**

Below is the partially implemented RTL code with missing sections:

```verilog
`timescale 1ns/1ps

module FindFasterClock(
    input  wire clk_A,
    input  wire clk_B,
    input  wire rst_n,            // Active-low reset
    output reg  A_faster_than_B,  // 1 if clk_A is measured faster
    output reg  valid             // 1 once both clocks have measured a period
);

    //----------------------------------------
    // Internal signals
    //----------------------------------------
    reg        measure_B;          
    reg [31:0] b_count;            
    reg [31:0] periodA;            
    reg        done_A;             
    reg        measure_A;
    reg [31:0] a_count;
    reg [31:0] periodB;            
    reg        done_B;

    // A-domain FSM for measuring "periodA"
    reg [1:0] stateA;  
    localparam A_IDLE    = 2'd0,
               A_COUNT   = 2'd1,
               A_DONE    = 2'd2;
    // B-domain FSM for measuring "periodB"
    reg [1:0] stateB;
    localparam B_IDLE    = 2'd0,
               B_COUNT   = 2'd1,
               B_DONE    = 2'd2;

    // Clock A FSM
    always @(posedge clk_A or negedge rst_n) begin
        if (!rst_n) begin
            stateA <= A_IDLE;
            measure_B <= 0;
            b_count <= 0;
            periodA <= 0;
            done_A <= 0;
        end else begin
            case (stateA)
                A_IDLE: begin
                    // Insert code here to: Complete the transition logic
                end
                A_COUNT: begin
                    // Insert code here to: Capture b_count and transition to A_DONE
                end
                A_DONE: begin
                    // Insert code here to: Handle any optional reset or idle logic
                end
                default: stateA <= A_IDLE;
            endcase
        end
    end

    // Clock B FSM
    always @(posedge clk_B or negedge rst_n) begin
        if (!rst_n) begin
            stateB <= B_IDLE;
            measure_A <= 0;
            a_count <= 0;
            periodB <= 0;
            done_B <= 0;
        end else begin
            case (stateB)
                B_IDLE: begin
                    // Insert code here to: Complete the transition logic
                end
                B_COUNT: begin
                    // Insert code here to: Capture a_count and transition to B_DONE
                end
                B_DONE: begin
                    // Insert code here to: Handle any optional reset or idle logic
                end
                default: stateB <= B_IDLE;
            endcase
        end
    end

    // In B-domain, if measure_B=1, increment b_count on each B rising edge
    always @(posedge clk_B or negedge rst_n) begin
        if (!rst_n) begin
            b_count <= 0;
        end else if (measure_B) begin
            // Insert code here to: Increment b_count
        end
    end

    // In A-domain, if measure_A=1, increment a_count on each A rising edge
    always @(posedge clk_A or negedge rst_n) begin
        if (!rst_n) begin
            a_count <= 0;
        end else if (measure_A) begin
            // Insert code here to: Increment a_count
        end
    end

    // Combine results
    // valid = done_A && done_B
    always @(*) begin
        if (!rst_n) begin
            valid = 0;
            A_faster_than_B = 0;
        end else begin
            valid = (done_A && done_B);
            if (valid) begin
                // Insert code here for: Compare periodA and periodB
            end else begin
                A_faster_than_B = 0;
            end
        end
    end

endmodule
```

---

### **Task**

Complete the missing sections of the RTL code to implement the following:

1. **FSM Transitions** for both `clk_A` and `clk_B` domains (`stateA` and `stateB`).
2. **Counter Increment Logic** for `b_count` and `a_count`.
3. **Output Logic** to set `valid` and compare `periodA` and `periodB`.

Could you make sure the completed code is synthesizable and follows the design specifications?

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
