Complete the given partially written module named **axis_border_gen_with_resize** that integrates two key functionalities:

**Image Resizing**: Resize an input image from a higher resolution (`IMG_WIDTH_IN`, `IMG_HEIGHT_IN`) to a lower resolution (`IMG_WIDTH_OUT`, `IMG_HEIGHT_OUT`).
**Border Generation**: Add a border of configurable width and color to the resized image.

Both the sub-modules as well top module are expected to axis stream based. 


## **Module Specification**

### **Module Name:**  
`axis_image_border_gen_with_resizer`

### **Submodules:**  
1. **`axis_image_resizer`**  
   - Dynamically resizes the input image from a higher resolution (`IMG_WIDTH_IN`, `IMG_HEIGHT_IN`) to a lower resolution (`IMG_WIDTH_OUT`, `IMG_HEIGHT_OUT`).
   - Resizing is achieved by downsampling rows and columns based on scaling factors.

2. **`axis_image_border_gen`**  
   - Adds a border of configurable color (`BORDER_COLOR`) and width to the resized image.
   - The border pixels are identified based on their row (`y_count`) and column (`x_count`) indices.

## Implementation Details

1. **Image Resizer (`axis_image_resizer`):**
   - Use counters to determine pixel positions (x_count, y_count) for downscaling.
   - Compute downsampling factors (X_SCALE, Y_SCALE) based on the input and output dimensions.
   - Pass only the selected pixels to the output stream.
   - The input ready signal (`s_axis_tready`) is asserted when the resizer can accept input data which depends on axis_image_border_gen is available to accept the pixels.
   - Ensures the correct handling of AXI-Stream control signals
   - Control Signals:
     - `s_axis_tready`: The resizer asserts this signal to indicate readiness to accept input data. It remains high as long as the downstream module (`axis_image_border_gen`) is also ready (`m_axis_tready`).
     - `m_axis_tvalid`: Asserted when valid resized pixel data is available at the output.
     - `m_axis_tlast`: Signals the end of a resized row.
     - `m_axis_tuser`: Propagates the start-of-frame information from the input to the resized output.
    - Data Handling:
       - Only pixels that align with the downsampling grid (based on X_SCALE and Y_SCALE) are passed to the output.

2. **Border Generator (`axis_image_border_gen`):**
   - Adds a border around the resized image.
   - Replace border pixels with the BORDER_COLOR value.
   - The ready signal (`s_axis_tready`) is asserted when the current pixel is **not a border pixel**.
   - Control Signals:
     - `s_axis_tready`: Asserted when the module is ready to process non-border pixel data.
     - `m_axis_tvalid`: Asserted when valid pixel data (either border or non-border) is available at the output.
     - `m_axis_tlast`: Signals the end of a row, including the border.
     - `m_axis_tuser`: Propagates the start-of-frame information from the input to the bordered output.
   - Data Handling:
      - For border pixels, the output data is replaced with the configured BORDER_COLOR.
      - For non-border pixels, the input pixel data is passed to the output.

3. **axis_border_gen_with_resize**
    - Modue Integrates `axis_image_resizer` and `axis_image_border_gen` into a single module.
    - Control Signals:
       - The input stream control signals (`s_axis_tdata`, `s_axis_tvalid`, `s_axis_tready`, `s_axis_tlast`, `s_axis_tuser`) are directly connected to the `axis_image_resizer`.
       - The output of the `axis_image_resizer` becomes the input to the `axis_image_border_gen`.
       - The final output stream control signals (`m_axis_tdata`, `m_axis_tvalid`, `m_axis_tready`, `m_axis_tlast`, `m_axis_tuser`) are managed by the `axis_image_border_gen`.

## Output Expectations
The generated RTL should:
 - Adhere to the AXI-Stream protocol.
 - Implement both image resizing and border generation.
 - Be parameterizable for dynamic configuration.


```verilog
module axis_image_border_gen_with_resizer #(
    parameter IMG_WIDTH_IN  = 640,          // Input image width
    parameter IMG_HEIGHT_IN = 480,          // Input image height
    parameter IMG_WIDTH_OUT = 320,          // Resized image width
    parameter IMG_HEIGHT_OUT = 240,         // Resized image height
    parameter BORDER_COLOR  = 16'hFFFF,     // Border pixel color
    parameter DATA_WIDTH    = 16            // Pixel data width
)(
    input  wire                clk,          // Clock signal
    input  wire                resetn,       // Active-low reset
    input  wire [DATA_WIDTH-1:0] s_axis_tdata, // Input pixel data
    input  wire                s_axis_tvalid, // Input valid signal
    output wire                s_axis_tready, // Input ready signal
    input  wire                s_axis_tlast,  // Input end-of-row signal
    input  wire                s_axis_tuser,  // Input start-of-frame signal
    output wire [DATA_WIDTH-1:0] m_axis_tdata, // Output pixel data
    output wire                m_axis_tvalid, // Output valid signal
    input  wire                m_axis_tready, // Output ready signal
    output wire                m_axis_tlast,  // Output end-of-row signal
    output wire                m_axis_tuser   // Output start-of-frame signal
);

    // INSERT: Add internal signals and submodule instantiations here.

endmodule
```

``` verilog
module axis_image_resizer #
(
    parameter IMG_WIDTH_IN  = 640,
    parameter IMG_HEIGHT_IN = 480,
    parameter IMG_WIDTH_OUT = 320,
    parameter IMG_HEIGHT_OUT = 240,
    parameter DATA_WIDTH    = 16
)
(
    input  wire                  clk,
    input  wire                  resetn,
    input  wire [DATA_WIDTH-1:0] s_axis_tdata,
    input  wire                  s_axis_tvalid,
    output                       s_axis_tready,
    input  wire                  s_axis_tlast,
    input  wire                  s_axis_tuser,
    
    output reg [DATA_WIDTH-1:0]  m_axis_tdata,
    output reg                   m_axis_tvalid,
    input  wire                  m_axis_tready,
    output reg                   m_axis_tlast,
    output reg                   m_axis_tuser
);

    // Internal counters for input and output
    reg [15:0] x_count_in, y_count_in;
    reg [15:0] x_count_out, y_count_out;

    // Downsampling factors
    localparam X_SCALE = ;
    localparam Y_SCALE = ;

    // Control logic for input and output data
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            x_count_in <= 0;
            y_count_in <= 0;
            x_count_out <= 0;
            y_count_out <= 0;
            m_axis_tvalid <= 0;
            m_axis_tlast <= 0;
            m_axis_tuser <= 0;
            m_axis_tdata <= 0;
        end else if (s_axis_tvalid && s_axis_tready) begin
            // Add partial resizing logic here...
        end
    end

    // Add logic for Ready signal generation

endmodule
```

```verilog
`timescale 1ps / 1ps

module axis_image_border_gen #
(
    parameter IMG_WIDTH  = 336,               // Image width (X resolution)
    parameter IMG_HEIGHT = 256,               // Image height (Y resolution)
    parameter BORDER_COLOR = 16'hFFFF,      // Border pixel value
    parameter DATA_MASK    = 16'h0000       // Mask for input pixels
)
(
    input  wire            clk,              // AXI clock
    input  wire            resetn,           // Active-low reset

    input  wire [15:0]     s_axis_tdata,     // Input stream data
    input  wire            s_axis_tvalid,    // Input data valid
    output wire            s_axis_tready,    // Output ready
    input  wire            s_axis_tlast,     // Input last signal
    input  wire            s_axis_tuser,     // Frame start signal

    output wire [15:0]     m_axis_tdata,     // Output stream data
    output wire            m_axis_tvalid,    // Output data valid
    input  wire            m_axis_tready,    // input ready
    output wire            m_axis_tlast,     // Output last signal
    output wire            m_axis_tuser      // Frame start signal
);

    // State Definitions
    localparam ST_IDLE          = 3'd0;
    localparam ST_ROW_FIRST     = 3'd1;
    localparam ST_PROCESS_ROW   = 3'd2;
    localparam ST_BORDER_ROW    = 3'd3;
    localparam ST_ROW_LAST      = 3'd4;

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


    // Output Control Signals
    assign m_axis_tdata  = (is_border_pixel) ? BORDER_COLOR : (s_axis_tdata);
    assign m_axis_tvalid = (is_border_pixel) ? border_valid : s_axis_tvalid;
    assign m_axis_tlast  = (x_count == IMG_WIDTH + 1);
    assign m_axis_tuser  = s_axis_tuser;

    // Add logic for Ready signal generation

    // FSM and Counter Logic
    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            state   <= ST_IDLE;
            x_count <= 16'd0;
            y_count <= 16'd0;
        end else begin
            state <= next_state;
            if(state == ST_IDLE) begin
                x_count <= 16'd0;
                y_count <= 16'd0;
            end 
            else if (m_axis_tvalid && m_axis_tready) begin
                if (x_count == IMG_WIDTH + 1) begin
                    x_count <= 16'd0;
                    y_count <= y_count + 1'b1;
                end else begin
                    x_count <= x_count + 1'b1;
                end
            end
        end
    end

    // Next State Logic
    always @(*) begin
        case (state)
            ST_IDLE: begin
                if (s_axis_tuser) begin
                    next_state = ST_ROW_FIRST;
                end else begin
                    next_state = ST_IDLE;
                end
            end
            ST_ROW_FIRST: begin
                if (x_count == IMG_WIDTH + 1) begin
                    next_state = ST_PROCESS_ROW;
                end else begin
                    next_state = ST_ROW_FIRST;
                end
            end
            ST_PROCESS_ROW: begin
                if (x_count == IMG_WIDTH + 1 && y_count == IMG_HEIGHT) begin
                    next_state = ST_BORDER_ROW;
                end else begin
                    next_state = ST_PROCESS_ROW;
                end
            end
            ST_BORDER_ROW: begin
                if (x_count == IMG_WIDTH + 1) begin
                    next_state = ST_ROW_LAST;
                end else begin
                    next_state = ST_BORDER_ROW;
                end
            end
            ST_ROW_LAST: begin
                next_state = ST_IDLE;
            end
            default: next_state = ST_IDLE;
        endcase
    end

// Add logic for valid border identification

endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
