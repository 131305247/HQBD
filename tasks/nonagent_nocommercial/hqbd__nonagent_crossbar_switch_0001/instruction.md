Complete the given partial SystemVerilog RTL code for a 4x4 crossbar switch. This switch dynamically routes data between 4 input ports (`in0`, `in1`, `in2`, `in3`) and 4 output ports (`out0`, `out1`, `out2`, `out3`), with routing determined by the 2 MSBs of the input data (destination port ID). The crossbar assigns the highest priority to `in0` (input port 0), followed by `in1` (input port 1), `in2` (input port 2), and finally `in3` (input port 3). Active high input valid signals (`valid_in0`, `valid_in1`, `valid_in2`, `valid_in3`) indicate when valid data is available on an input port, and active high output valid signals (`valid_out0`, `valid_out1`, `valid_out2`, `valid_out3`) indicate when valid data is available on an output port. If multiple inputs arrive simultaneously, only the highest priority input will pass, and the others will be dropped. The design should be synchronized with the rising edge of the clock with the output appearing one clock cycle after the input. The reset should be asynchronous and active low and all output data and valid signals should be zero when it is asserted.


```verilog
module crossbar_switch #(
    parameter DATA_WIDTH = 8,  // Parameterized data width
    localparam NUM_PORTS = 4,
    localparam DATA_WIDTH_IN = (DATA_WIDTH + $clog2(NUM_PORTS))
)(
    input  logic                        clk,        // Clock signal
    input  logic                        reset,      // Reset signal
    // Input data and destination IDs
    input  logic [DATA_WIDTH_IN-1 :0]  in0, in1, in2, in3,  // Input data
    input  logic                       valid_in0, valid_in1, valid_in2, valid_in3,  // Input data valid
    // Output data
    output logic  [DATA_WIDTH-1:0]      out0, out1, out2, out3,  // Output data
    output logic                        valid_out0, valid_out1, valid_out2, valid_out3  // Output data valid
);
    // Internal Signals
    logic [$clog2(NUM_PORTS)-1 : 0] dest0,dest1,dest2,dest3;           // Destination ID for each input

    // ----------------------------------------
    // - Procedural blocks
    // ----------------------------------------
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            out0 <= 0;
            out1 <= 0;
            out2 <= 0;
            out3 <= 0;
            valid_out0 <= 1'b0;
            valid_out1 <= 1'b0;
            valid_out2 <= 1'b0;
            valid_out3 <= 1'b0;
        end else begin
            out0 <= 0 ;
            out1 <= 0 ;
            out2 <= 0 ;
            out3 <= 0 ;
            valid_out0 <= 1'b0;
            valid_out1 <= 1'b0;
            valid_out2 <= 1'b0;
            valid_out3 <= 1'b0;

            if (valid_in0 == 1) begin

                    // Insert code for Input 0 Port here

            end else if (valid_in1 == 1) begin

                    // Insert code for Input 1 Port here

            end else if (valid_in2 == 1) begin

                    // Insert code for Input 2 Port here
 
            end else if (valid_in3 == 1) begin

                    // Insert code for Input 3 Port here

            end else begin
                out0 <= 0 ;
                out1 <= 0 ;
                out2 <= 0 ;
                out3 <= 0 ;
            end
        end
    end

    // ----------------------------------------
    // - Combinational Assignments
    // ----------------------------------------
    assign dest0 = in0 [DATA_WIDTH_IN-1 : DATA_WIDTH_IN-2] ; // Destination port ID for in0 data
    assign dest1 = in1 [DATA_WIDTH_IN-1 : DATA_WIDTH_IN-2] ; // Destination port ID for in1 data
    assign dest2 = in2 [DATA_WIDTH_IN-1 : DATA_WIDTH_IN-2] ; // Destination port ID for in2 data
    assign dest3 = in3 [DATA_WIDTH_IN-1 : DATA_WIDTH_IN-2] ; // Destination port ID for in3 data

endmodule
``` 

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
