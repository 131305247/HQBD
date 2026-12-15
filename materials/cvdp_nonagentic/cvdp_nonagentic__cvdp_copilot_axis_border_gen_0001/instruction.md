## Design an AXI Stream Image Border Generator Module

The `axis_image_border_gen` module processes an input AXI Stream data stream representing an image, adding a customizable border to the image. The border is generated with a specified pixel value and surrounds the image data based on configurable image dimensions. The module operates on a clocked AXI Stream interface.

Complete the provided design using SystemVerilog to achieve the following functionality:

### Parameters:
- `IMG_WIDTH` (default: 336): Specifies the width (X resolution) of the image in pixels.
- `IMG_HEIGHT` (default: 256): Specifies the height (Y resolution) of the image in pixels.
- `BORDER_COLOR` (default: 16'hFFFF): Pixel value used for the border.
- `DATA_MASK` (default: 16'h0000): Mask applied to input pixel data.

### Inputs:
- `clk`: Clock signal for AXI interface, driving the FSM transitions, operating at a 50:50 duty cycle. clk operating frequency is 100Mhz (10ns)
- `resetn`: Active-low asynchronous reset signal.
- `s_axis_tdata[15:0]`: Input pixel data from the AXI Stream.
- `s_axis_tvalid`: Input data valid signal.
- `s_axis_tlast`: Input signal marking the last pixel in a row.
- `s_axis_tuser`: Signal indicating the start of a frame and transmission.
- `m_axis_tready`: Input signal indicating readiness to send output data.

### Outputs:
- `m_axis_tdata[15:0]`: Output pixel data with the border applied.
- `m_axis_tvalid`: Output data valid signal.
- `m_axis_tlast`: Signal marking the last pixel in a row for the output.
- `m_axis_tuser`: Signal indicating the start of an output frame.
- `s_axis_tready`: Indicates readiness to accept input data.

### Behavior

#### Reset Behavior
- On reset, when `resetn` is asserted:
    - The internal state resets to `ST_IDLE`.
    - The X and Y counters (`x_count` and `y_count`) are set to 0.
    - Output signals are reset to their default state.

#### Border Generation
- The module checks if a pixel belongs to the border by evaluating the current pixel position (`x_count`, `y_count`) against the image boundaries.
- Pixels belonging to the top, bottom, left, and right edges are added with the `BORDER_COLOR` value.

#### State Machine
- The design uses a finite state machine (FSM) with the following states:
    - **ST_IDLE**: Waits for a new frame start (`s_axis_tuser`).
    - **ST_ROW_FIRST**: Processes the first row, applying the top border.
    - **ST_PROCESS_ROW**: Processes the middle rows, passing through the input pixel data along with the left and right borders.
    - **ST_BORDER_ROW**: Applies the bottom border.
    - **ST_ROW_LAST**: Completes processing and transitions back to `ST_IDLE`.

#### Counters and Control Signals
- `x_count`: Tracks the current pixel position in the row.
- `y_count`: Tracks the current row number.
- `is_border_pixel`: Combines conditions to determine if the current pixel is part of the border.
- `border_valid`: Indicates if the current pixel is a border pixel.

### Interface Constraints and Assumptions:
- The input data stream is synchronized to the clock (`clk`) signal.
- The module assumes that `s_axis_tvalid` and `m_axis_tready` are asserted appropriately to maintain continuous data flow.
- Input and output AXI Stream signals adhere to standard AXI Stream protocol constraints.

```verilog
`timescale 1ps / 1ps

module axis_image_border_gen #(
    parameter IMG_WIDTH  = 336,               // Image width (X resolution)
    parameter IMG_HEIGHT = 256,              // Image height (Y resolution)
    parameter BORDER_COLOR = 16'hFFFF,       // Border pixel value
    parameter DATA_MASK    = 16'h0000        // Mask for input pixels
)(
    input  wire            clk,              // AXI clock
    input  wire            resetn,           // Active-low reset

    // AXI Stream input interface
    input  wire [15:0]     s_axis_tdata,     // Input stream data
    input  wire            s_axis_tvalid,    // Input data valid
    output wire            s_axis_tready,    // Output ready
    input  wire            s_axis_tlast,     // Input last signal
    input  wire            s_axis_tuser,     // Frame start signal

    // AXI Stream output interface
    output wire [15:0]     m_axis_tdata,     // Output stream data
    output wire            m_axis_tvalid,    // Output data valid
    input  wire            m_axis_tready,    // Input ready
    output wire            m_axis_tlast,     // Output last signal
    output wire            m_axis_tuser      // Frame start signal
);

   // Add state definitions

    // State and Counter Registers
    reg [2:0] state, next_state;
    reg [15:0] x_count, y_count;
    reg border_valid;


    // Internal Control Signals
    wire is_top_row     = (y_count == 16'd0);
    wire is_bottom_row  = (y_count == IMG_HEIGHT + 1);
    wire is_left_border  = (x_count == 16'd0);
    wire is_right_border = (x_count == IMG_WIDTH + 1);
    wire is_border_pixel = (is_top_row || is_bottom_row || is_left_border || is_right_border);

   // Add logic for AXIS output signals

    // FSM and Counter Logic
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            // Reset the variables
        end else begin
            // Insert FSM transitions and counter update logic here
        end
    end

    // Add the FSM logic for transitioning between states.

    // Implement valid border detection.

    // Handle AXI Stream protocol signals (`tvalid`, `tready`).

endmodule

```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
