Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `square_root_seq` module. The assertions should ensure correct FSM transitions, root calculation, and termination conditions.  

## **RTL Design Overview**  
The `square_root_seq` module implements a **sequential square root calculator** using **subtractive iteration**. It determines the integer square root of an input value by continuously subtracting odd numbers from the input number and counting how many times this can be done before the remainder becomes smaller than the current odd number.

### **Key Components of the Module**  
- **`state`**: FSM state (`IDLE` or `COMPUTE`).  
- **`remainder`**: Holds the value being reduced through subtraction.  
- **`odd`**: Tracks the next odd number to subtract from `remainder`.  
- **`root`**: Holds the current computed square root value.  
- **`final_root`**: Stores the final computed square root once the computation completes. `WIDTH/2` bit wide output.
- **`done`**: Active high signal indicates when the computation is complete.  
- **`clk`**: Clock signal. Design is synchronized to the posedge of this clock.  
- **`rst`**: Asynchronous active-high reset signal.  
- **`start`**: Active-high signal that initiates the computation.  
- **`num`**: Input number for which the square root is computed. `WIDTH` bit wide input. 

## **Assertion Details**  
The assertions should verify the following conditions:  

- **FSM State Transition:**  
  - The FSM must transition from `IDLE` to `COMPUTE` on the next rising clock edge after `start` is asserted.  

- **Final Root Assignment:**  
  - When `done` is asserted, `final_root` should **match the computed `root` value** from the previous clock cycle.  

- **Root Increment Behavior:**  
  - When `remainder >= odd` in `COMPUTE` state, `root` should **increment by 1** at the next clock cycle.  

- **Odd Increment Behavior:**  
  - When `remainder >= odd` in `COMPUTE` state, `odd` should **increment by 2** at the next clock cycle.  

- **Computation Termination:**  
  - `done` should be **asserted only when `remainder` is less than `odd`**, signaling the end of the computation.  

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
