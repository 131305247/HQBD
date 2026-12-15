Complete the partial system Verilog module `run_length` encoding (RLE) with configurable data width for tracking consecutive input values in a binary data stream.

## Module Description

The `run_length` module calculates and outputs the length of consecutive identical values (runs) within an input binary data stream, with configurable output width.


## Functional Requirements
1. **Run-Length Calculation**:
   - Track the number of consecutive bits with the same `data_in` value.
   - If `data_in` matches the previous input value, increment the internal counter until it reaches the maximum value (`DATA_WIDTH` ). 
   - If `data_in` differs from the previous input, reset the internal counter to 1 and update `run_value` to reflect the previous run.

2. **Saturation Handling**:
   - Ensure that the internal counter saturates at `DATA_WIDTH`.
   - When the internal counter reaches the maximum value of `DATA_WIDTH`, output `run_value` and reset the internal counter to 1 for the new sequence.

3. **Output Control**:
   - Update `data_out` to the value of the previous input when the present `data_in` is different from the `data_in` value of the previous clock cycle.
   - `valid` is HIGH when the incoming `data_in` bit count reaches the `DATA_WIDTH` and becomes LOW after a clock cycle. It also becomes HIGH, when the `data_in` at the current clock cycle is not equal to the value during the previous clock cycle


## Edge Cases and Constraints
- Maximum run length: Ensure the module handles the maximum run length without overflow.
- Transition detection: Accurately detect transitions in `data_in` to output the current run length and reset counters appropriately.
- The design must operate on the positive edge of the clock.


````wavedrom

{"signal": [
  {"name": "clk", "wave": "P..............................."},
  {"name": "reset_n", "wave": "..nh.........plnh..............."},
  { "name": "data_in",  "wave": "...nh......pl..........nh.pl...." },
  { "name": "prev_data_in",  "wave": "0...H.......L...........H..L...." },
  {"name": "valid", "wave": "0...Hl......Hl..........Hl..Hl.."},
  { "name": "data_out",  "wave": "0...........Hl..............Hl.."},
  { "name": "run_value[DATA_WIDTH-1:0]",  "wave": "=...=.......==..........=...=...", "data": ["0","1","8","0","8","3"] },
  { "name": "DATA_WIDTH", "wave": "x=..............................=" ,"data": ["8"] }
],
  "head": {
    "text": "Module:: RUN_LENGTH"
  }
}
``````

## Partial RTL code
```verilog
module run_length
#(
    parameter DATA_WIDTH = 8                        // Width of the output run-length counter
)
(
    input wire clk,                                 // Clock signal      
    input wire reset_n,                             // Active-low reset signal     
    input wire data_in,                             // Input data stream
    output reg  data_out,                           // Output data to indicate the previous data_in
    output reg [$clog2(DATA_WIDTH):0] run_value,    // Output the run length value 
    output reg valid                                // Output valid flag for run length 

);
    reg [$clog2(DATA_WIDTH):0] run_length;
    reg prev_data_in;

    
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            run_length   <= 'b0;           
            run_value    <= 'b0;	       
            prev_data_in <= 1'b0;			               
        end
        else begin
       // Insert code here for runlength coding logic  
    


   
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            valid    <= 1'b0;				                
            data_out <= 1'b0;				                
        end 
        else begin
        //Insert code here for handling valid and data_out signals of runlength coding logic  



   ```   

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
