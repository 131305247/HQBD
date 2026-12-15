Complete the SystemVerilog RTL module given below named `elastic_buffer_pattern_matcher`, which takes input data and input pattern and compares the two with each other to output a signal that indicates if the input approximately matches the pattern within a specified error tolerance. The module should produce a synchronized output indicating whether the match criteria are met.

### **RTL Module Requirements**:

- **Parameters**:
     - `WIDTH` (Default 16, must be greater than 0): Bit-width of `i_data` and `i_pattern`.
     - `ERR_TOLERANCE` (Default 2, must be greater than 0): Consider `Error Tolerance` as the number of bits that are allowed to be mismatched between the `i_data` and `i_pattern`. Set this parameter as `Error Tolerance + 1`. 
  
- **Inputs**:
  - `clk`: Clock signal. The design should be synchronized to the positive edge of this clock signal.
  - `rst`: Active high synchronous reset. Resets `o_match` to 0.
  - `i_data [WIDTH-1:0]`: WIDTH bit wide binary input data to be matched.
  - `i_pattern [WIDTH-1:0]`: WIDTH bit wide binary input pattern to be matched against.

- **Outputs**:
  - `o_match`: Output signal indicating a match found between the `i_data` and `i_pattern`. 
     - `1` if a match is found
     - `0` otherwise.

- **Latency** :
   - 1 clock cycle.
 
- **Behaviour** :
   - On every positive edge of the clock compare all bits of `i_data` with `i_pattern`, and calculate the number of mismatched bits.
   - If the number of mismatched bits is less than `Error Tolerance`, the module declares a valid match by setting `o_match = 1`.
   - If the number of mismatched bits exceeds `Error Tolerance`, the module sets `o_match = 0`.

Requirement: 
   - Complete the function `ones_count` that calculates the number of bits that are `1` in the data given to the function.
   - Use the function and complete the module that compares `i_data` and `i_pattern` and set the final output.

RTL module
```
module elastic_buffer_pattern_matcher #(
   parameter WIDTH  = 16,
   parameter ERR_TOLERANCE  = 2
   )(
   input                         clk      , // clock input
   input                         rst      , // Active high synchronous reset
   input         [WIDTH-1:0]     i_data   , // input data to be matched
   input         [WIDTH-1:0]     i_pattern, // pattern to be matched against
   output logic                  o_match    // output indicating a match between the pattern and i_data.
);

// Insert Code here to declare internal variables

// Matching logic
always_comb begin
   // Insert Code here to complete pattern matching logic
   err_count        = ones_count(xor_data);
   
end

// Insert code here to set the final output

//The following function counts the number of ones.
function [$clog2(WIDTH):0] ones_count;
   input [WIDTH-1:0] i_data;
   
   // Insert Code here to complete the function

endfunction
endmodule
```

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
