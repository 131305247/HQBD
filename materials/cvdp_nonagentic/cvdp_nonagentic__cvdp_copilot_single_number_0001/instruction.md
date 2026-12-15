Complete the module named `unique_number_identifier` in Verilog to identify a unique number from a series of input numbers. The module should output the unique number, if present, while meeting the specifications below.

---

## **Module Specification**

### **Inputs:**  
- `i_clk`: Clock signal, positive edge triggered.  
- `i_rst_n`: Active-low asynchronous reset signal.  
- `i_ready`: Signal that asserts when input data is valid.  
- `i_number [p_bit_width-1:0]`: Input data bus representing the current number in the series.  

### **Outputs:**  
- `o_unique_number [p_bit_width-1:0]`: Outputs the unique number or `0` when all numbers appear in pairs.  

### **Parameters:**  
- `p_bit_width` (default: 8): Bit width of the input numbers.  
---

## **Behavioral Description**

1. **Input Reception:**  
   - The input `i_number` is read on the rising edge of `i_clk` only when `i_ready` is asserted.  

2. **Unique Number Identification:**  
   - The module should identify a single unique number from the series of inputs.  
   - All input numbers are guaranteed to appear exactly twice except for the unique number.  

3. **Output Behavior:**  
   - The output `o_unique_number` should continuously update while `i_ready` is asserted.  
   - When `i_ready` desserts, `o_unique_number` retains its last value, reflecting the identified unique number or `0` if all numbers appeared twice.  
   - When `i_ready` asserts again then the calculation starts from where it stopped due to `i_ready` desertion.
   - When `i_rst_n` is triggered, `o_unique_number` and all the internal registers should reset to `0`.

4. **Reset:**  
   - An active-low asynchronous reset (`i_rst_n`) will clear all internal states and reset `o_unique_number` to `0`.

## **Assumptions**
  - All the inputs are synchronous to i_clk.
---

## **Task: Complete the Verilog Implementation**

Using the provided specifications, complete the following Verilog template. Ensure correctness, proper parameterization, and synthesizability.  

```verilog
module unique_number_identifier #( 
    parameter p_bit_width = 8, 
    parameter p_max_numbers = 16 
)(
    input wire i_clk, 
    input wire i_rst_n, 
    input wire i_ready, 
    input wire [p_bit_width-1:0] i_number, 
    output reg [p_bit_width-1:0] o_unique_number 
);

// Insert your implementation here

endmodule

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
