Design a **Bus Arbiter** using a Finite State Machine (FSM) in Verilog. The arbiter controls access to a shared bus between two requesters, `req1` (Master 1) and `req2` (Master 2), and outputs corresponding grant signals, `grant1` and `grant2`. The design must prioritize `req2` when both requests are active and support an asynchronous reset (active high).

### Outline of the Verilog Module:
```verilog
module bus_arbiter (
    input wire reset,
    input wire clk,
    input wire req1,
    input wire req2,
    output reg grant1,
    output reg grant2
);
    // State encoding using localparam
    localparam IDLE    = 3'b000,
               GRANT_1 = 3'b001,
               GRANT_2 = 3'b010,
               CLEAR   = 3'b011;

    // State registers
    reg [2:0] state;
    reg [2:0] next_state;

    // Sequential logic for state transition
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
        end else begin
            state <= next_state;
        end
    end

    // Combinational logic for next state
    always @(*) begin
        // Default assignments
        next_state = state;

        case (state)
            // State cases and transitions based on req1 and req2
        endcase
    end

    // Output logic
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            grant1 <= 1'b0;
            grant2 <= 1'b0;
        end else begin
            // Grant assignments based on next_state
        end
    end

endmodule
```

### Key Features:
1. **State Machine**:
   - **IDLE**: No requests are active, both `grant1` and `grant2` deasserted.
   - **GRANT_1**: Master 1 (`req1`) is granted access.
   - **GRANT_2**: Master 2 (`req2`) is granted access.
   - **CLEAR**: Intermediate state to clear grants when requests are deasserted.

2. **State Transitions**:
   - Arbiter starts in `IDLE` after reset.
   - `GRANT_2` state is prioritized when both `req1` and `req2` are asserted simultaneously.
   - If `req1` deasserts, transition to `CLEAR` before going back to `IDLE` or serving another request.

3. **Output Logic**:
   - `grant1` and `grant2` are driven based on the next state of the FSM.
   - Asynchronous reset deasserts both `grant1` and `grant2`.

---

### Example Case:

1. **Initial State**:  
   FSM is in `IDLE`. No requests (`req1 = 0`, `req2 = 0`).

2. **Step 1**:  
   `req1` asserts (`req1 = 1`, `req2 = 0`).  
   Transition to `GRANT_1`, assert `grant1`.

3. **Step 2**:  
   `req2` asserts (`req1 = 1`, `req2 = 1`).  
   Transition to `GRANT_2`, deassert `grant1`, assert `grant2`.

---

### Edge Cases:

1. **Simultaneous Requests**:  
   If both `req1` and `req2` assert, prioritize `req2` (`GRANT_2`).

2. **Deassertion of Requests**:  
   Transition to `CLEAR` and return to `IDLE` when requests are deasserted.

3. **Reset**:  
   On reset, transition to `IDLE` and deassert both `grant1` and `grant2`.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
