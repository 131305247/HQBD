Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `cascaded_adder` module. The assertions should ensure correct reset behavior, data latching, valid signal propagation, and output correctness.  

## **RTL Design Overview**  
The `cascaded_adder` module implements a **multi-stage adder tree** that sums `IN_DATA_NS` input values. It registers the input, processes the sum based on **pipeline register control bits (`REG`)**, and propagates the valid signal through a pipeline.  

### **Parameters**
 - **`IN_DATA_WIDTH` (default = 16):** Specifies the bit-width of each individual input data element.
 - **`IN_DATA_NS` (default = 4):** Defines the number of input data elements to be summed.
 - **REG (default = 4'b1010):** Controls whether each intermediate stage in the adder tree will be registered or combinational. Each bit of REG corresponds to one summation stage, starting from the least significant bit (LSB) at the first stage.
     - **`1`**: The stage will be registered, introducing a clock cycle latency.
     - **`0`**: The stage will be combinational, with no added latency.
     - The width of REG should match `IN_DATA_NS` to allow control over each stage in the adder tree. 
     
### **Key Components of the Module**  

- **`i_data_ff`**: Stores the registered input data.  
- **`in_data_2d`**: Converts the flattened input array into a 2D structure for addition.  
- **`sum_stage`**: Stores intermediate sum results in a cascaded manner.  
- **`valid_ff`**: Registers the input `i_valid` signal.  
- **`valid_pipeline`**: Propagates `valid_ff` with configurable latency based on `REG`.  
- **`o_valid`**: Active high signal indicating when output data is valid.  
- **`o_data`**: Final output sum after cascading through `sum_stage`.  
- **`clk`**: Clock signal. Design is synchronized to the posedge of this clock.  
- **`srst`**: Synchronous active-high reset signal.  
- **`i_valid`**: Active-high signal indicating valid input data.  
- **`i_data`**: Flattened array of `IN_DATA_NS` input values.  

## **Assertion Details**  
The assertions should verify the following conditions:  

- **Reset Initialization Behavior:**  
  - When `srst` is asserted, `i_data_ff` and `valid_ff` should be **cleared to `0`** on the next clock cycle.  

- **Input Data Registration:**  
  - When `i_valid` is asserted, `i_data_ff` should **capture the value of `i_data`** on the next clock cycle.  

- **Valid Signal Latency:**  
  - The output `o_valid` should **assert after the expected latency**.  
  - The **expected latency** is determined by the **number of 1's in `REG` + 2**.  
  - To compute the number of 1's in `REG`, a function named **`count_ones`** can be implemented.  


- **Output Data Correctness:**  
  - When `o_valid` is high, `o_data` should **match `sum_stage[IN_DATA_NS-1]`** at the same time, ensuring correct summation.  

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
