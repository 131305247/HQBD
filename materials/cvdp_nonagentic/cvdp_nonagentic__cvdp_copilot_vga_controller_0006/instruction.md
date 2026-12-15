Complete the given partial SystemVerilog code for a VGA controller that uses a Moore state machine to manage horizontal and vertical synchronization. The VGA controller module generates synchronization signals (`hsync` and `vsync`), color outputs (RGB), and timing signals to drive a VGA-compatible display at a resolution of 640x480. The VGA controller divides each line and frame into active display, front porch, sync pulse, and back porch periods to ensure proper VGA timing.

### Design Specification:
- `Horizontal Timing FSM`: This module handles the horizontal timing and transitions through states to generate hsync and control the `h_counter`. The states are `H_ACTIVE_STATE`, `H_FRONT_STATE`, `H_PULSE_STATE`, and `H_BACK_STATE`.

- `Vertical Timing FSM`: This module manages vertical synchronization (`vsync`) and transitions through states that control the `v_counter`. The states are `V_ACTIVE_STATE`, `V_FRONT_STATE`, `V_PULSE_STATE`, and `V_BACK_STATE`.

- `VGA Controller`: This top-level module integrates the horizontal and vertical FSMs, generating all necessary signals for the VGA interface.

### Instructions for Completing the Code:
**1. Complete the Horizontal State Machine (`h_state`)**:

- `H_ACTIVE_STATE`:
Increment `h_counter` from 0 to `H_ACTIVE-1`.
Set `hsync` high (`hsync` = HIGH).
If `h_counter` reaches `H_ACTIVE-1`, transition to `H_FRONT_STATE`.

- `H_FRONT_STATE`:
Continue incrementing `h_counter` for `H_FRONT-1` cycles.
Set `hsync` high.
Transition to `H_PULSE_STATE` when `h_counter` == `H_FRONT-1`.

- `H_PULSE_STATE`:
Set `hsync` low (`hsync` = LOW) for `H_PULSE-1` cycles.
Increment `h_counter` until reaching `H_PULSE-1`, then transition to `H_BACK_STATE`.

- `H_BACK_STATE`:
Set `hsync` high.
Increment `h_counter` until reaching `H_BACK-1`.
Transition to `H_ACTIVE_STATE` and set `line_done` = `HIGH` for one cycle.

**2. Complete the Vertical State Machine (`v_state`)**:

- `V_ACTIVE_STATE`:
Increment `v_counter` at the end of each line (`line_done` == HIGH).
Set `vsync` high (`vsync` = HIGH).
If `v_counter` == `V_ACTIVE-1`, transition to `V_FRONT_STATE`.

- `V_FRONT_STATE`:
Increment `v_counter` for V_FRONT lines.
Transition to `V_PULSE_STATE` when `v_counter` == `V_FRONT-1`.

- `V_PULSE_STATE`:
Set `vsync` low (`vsync` = LOW) for `V_PULSE-1` lines.
Transition to `V_BACK_STATE` when complete.

- `V_BACK_STATE`:
Increment `v_counter` until reaching `V_BACK-1`.
Transition back to `V_ACTIVE_STATE`.

**3. Implement RGB Signal Handling**:

- During the active period (`H_ACTIVE_STATE` and `V_ACTIVE_STATE`), set `red`, `green`, and `blue` based on `color_in`.
- During other states, set RGB signals to zero.

### Partial System Verilog Code :
```verilog 

 module vga_controller (
    input logic clock,      // 25 MHz
    input logic reset,      // Active high
    input logic [7:0] color_in, // Pixel color data (RRRGGGBB)
    output logic [9:0] next_x,  // x-coordinate of NEXT pixel that will be drawn
    output logic [9:0] next_y,  // y-coordinate of NEXT pixel that will be drawn
    output logic hsync,     // HSYNC (to VGA connector)
    output logic vsync,     // VSYNC (to VGA connector)
    output logic [7:0] red, // RED (to resistor DAC VGA connector)
    output logic [7:0] green, // GREEN (to resistor DAC to VGA connector)
    output logic [7:0] blue, // BLUE (to resistor DAC to VGA connector)
    output logic sync,      // SYNC to VGA connector
    output logic clk,       // CLK to VGA connector
    output logic blank,      // BLANK to VGA connector
    output logic [7:0] h_state, // States of Horizontal FSM
    output logic [7:0] v_state, // States of Vertical FSM
);

    parameter logic [9:0] H_ACTIVE  =  10'd640;
    parameter logic [9:0] H_FRONT   =  10'd16;
    parameter logic [9:0] H_PULSE   =  10'd96;
    parameter logic [9:0] H_BACK    =  10'd48;
    parameter logic [9:0] V_ACTIVE  =  10'd480;
    parameter logic [9:0] V_FRONT   =  10'd10;
    parameter logic [9:0] V_PULSE   =  10'd2;
    parameter logic [9:0] V_BACK    =  10'd33;
    parameter logic LOW   = 1'b0;
    parameter logic HIGH  = 1'b1;
    parameter logic [7:0] H_ACTIVE_STATE  = 8'd0;
    parameter logic [7:0] H_FRONT_STATE   = 8'd1;
    parameter logic [7:0] H_PULSE_STATE   = 8'd2;
    parameter logic [7:0] H_BACK_STATE    = 8'd3;
    parameter logic [7:0] V_ACTIVE_STATE  = 8'd0;
    parameter logic [7:0] V_FRONT_STATE   = 8'd1;
    parameter logic [7:0] V_PULSE_STATE   = 8'd2;
    parameter logic [7:0] V_BACK_STATE    = 8'd3;

    
    logic line_done;
    logic [9:0] h_counter;
    logic [9:0] v_counter;
    
    always_ff @(posedge clock or posedge reset) begin
        if (reset) begin
            h_counter   <= 10'd0;
            v_counter   <= 10'd0;
            h_state     <= H_ACTIVE_STATE;
            v_state     <= V_ACTIVE_STATE;
            line_done   <= LOW;
        end
        else begin
            case (h_state)
                H_ACTIVE_STATE: begin
                   // Insert code to handle the active state (increment counter, set hsync, etc.)
                end
                H_FRONT_STATE: begin
                   // Insert code to handle the front porch period
                end
                H_PULSE_STATE: begin
                  // Insert code to handle the horizontal sync pulse
                end
                H_BACK_STATE: begin
                  // Insert code to handle the back porch period
                end
            endcase
            
            case (v_state)
                V_ACTIVE_STATE: begin
                    // Insert code to handle the active state (increment counter, set vsync, etc.)
                end
                V_FRONT_STATE: begin
                   // Insert code to handle the front porch period
                end
                V_PULSE_STATE: begin
                   // Insert code to handle the vertical sync pulse
                end
                V_BACK_STATE: begin
                   // Insert code to handle the back porch period
                end
            endcase
                 // Insert code to handle the RGB signals based on active states
            end
            else begin
                // Insert the code to handle the RGB signals for other states
            end
        end
    end
      
    
    assign clk = clock;
    assign sync = 1'b0;
    assign blank = hsync_reg & vsync_reg;

    assign next_x = (h_state == H_ACTIVE_STATE) ? h_counter : 10'd0;
    assign next_y = (v_state == V_ACTIVE_STATE) ? v_counter : 10'd0;


```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
