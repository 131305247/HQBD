Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `moving_average` module. The assertions should ensure correct reset behavior, memory operations, address control, and output conditions.  

## **RTL Design Overview**  
The `moving_average` module implements an **8-sample moving average filter**. It maintains a sliding window of the last **8 input samples**, computing the moving average by **adding the latest sample and subtracting the oldest sample**.  

### **Key Components of the Module**  
- **`memory`**: Stores the last 8 input samples.  
- **`sum`**: Maintains the cumulative sum of the stored values.  
- **`write_address`**: Tracks the position for writing new data.  
- **`next_address`**: Points to the next read location (oldest sample).  
- **`read_data`**: Holds the value of the oldest sample being removed from the sum.  
- **`clk`**: Clock signal. Design is synchronized to the posedge of this clock.  
- **`reset`**: Synchronous active-high reset signal.  
- **`enable`**: Active-high signal. Enables write, read, and sum updates.  
- **`data_in`**: 12-bit input data sample.  
- **`data_out`**: 12-bit output representing the computed moving average.  

## **Assertion Details**  
The assertions should verify the following conditions:  

- **Memory Reset Behavior:**  
  - When `reset` is asserted, all memory locations should be **cleared to `0`** at the next clock cycle.  

- **Write Address Validity:**  
  - `write_address` should always remain **within the valid range** (`0–7`).  

- **Read Data Validity:**  
  - `read_data` should always be **a previously stored value** from `memory`.  

- **Clock Enable Control:**  
  - When `enable` is **low**, `sum`, `memory`, `write_address`, and `read_data` should **retain their previous values**.  

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
