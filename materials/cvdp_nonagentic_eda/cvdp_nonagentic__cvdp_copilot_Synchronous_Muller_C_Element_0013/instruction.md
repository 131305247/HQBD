Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `sync_muller_c_element` module. The assertions should ensure correct reset behavior, pipeline data retention, and output conditions based on the input signals.  

## **RTL Design Overview**  
The `sync_muller_c_element` module implements a **Synchronous Muller C-element with pipeline stages**. It synchronizes Multi-bit input signals (`inp`) through a **pipeline of configurable depth (`PIPE_DEPTH`)** and produces an output (`out`) based on the logical states of the last pipeline stage.  

### **Key Components of the Module**  
- **`pipe`**: A pipeline register array storing intermediate states of input signals.  
- **`clk_en`**: Acive high signal. Enables pipeline updates and output on clock edges.  
- **`clr`**: Acive high signal. Clears the pipeline and output.  
- **`srst`**: Synchronous active high reset signal.  
- **`out`**: The final computed output based on the last stage of the pipeline.  
- **`clk`** Clock signal. Design is synchronized to the posedge of this clock
- **`[NUM_INPUT-1:0] inp`**: Input signals (NUM_INPUT-width vector)

## **Assertion Details**  
The assertions should verify the following conditions:  

- **Clear signal Behavior:**  
  - When `clr` is asserted, `out` should be **cleared to `0`** on the next clock cycle.  

- **Clock Enable Control:**  
  - When `clk_en` is **low**, the pipeline should **retain** its previous state.  

- **Output High Condition:**  
  - If all inputs in the **last pipeline stage** are **high**, then `out` should be `1`.  

- **Output Low Condition:**  
  - If all inputs in the **last pipeline stage** are **low**, then `out` should be `0`.  

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
