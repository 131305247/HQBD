Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `sorting_engine` module. The assertions should ensure that the module performs sorting correctly with the expected latency.

## **RTL Design Overview**  
`sorting_engine` receives an array of unsigned integers as input, sorts them using the bubble sort algorithm, and then provides the sorted array as output. The module is driven by a clock, has a reset mechanism, and provides a control signal to indicate when sorting is complete. Sorting arranges the elements of the array in ascending order, such that the smallest element is at index 0 and the largest element is at index N−1.

Bubble sort is a straightforward sorting algorithm that works by repeatedly comparing adjacent elements in an array and swapping them if they are out of order. Through multiple passes over the array, larger values "bubble" up toward the end of the array, while smaller values move toward the beginning. Eventually, after enough passes, the entire array becomes sorted. For this implementation perform (N)*(N-1) passes to sort the array of N elements. 

### **Key Components of the Module**       

**Parameters**
- `N`  (Default is 8, Greater than 0): Number of elements to sort
- `WIDTH`(Default is 8, Greater than 0): Bit-width of each input element

**Port List**
| Port Name               | Direction | Width          | Description                                                                                                                                                                                                                                                              |
|-------------------------|-----------|----------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `clk`                   | input     | 1 bit          | Main clock input. All operations occur on the rising edge of this signal.                                                                                                                                                                                                |
| `rst`                   | input     | 1 bit          | Active high, asynchronous reset. When asserted, resets the internal state machine and registers to their initial states.                                                                                                                                                 |
| `start`                 | input     | 1 bit          | Active high, pulse start signal to indicate that the input data is valid and that sorting should begin on the next clock cycle.                                                                                                                                          |
| `[N*WIDTH-1:0] in_data` | input     | N * WIDTH bits | Input data bus containing the entire unsorted array. Each element has WIDTH bits, and there are N elements.                                                                                                                                                              |
| `done`                  | output    | 1 bit          | Active high pulse, asserted for 1 clock cycle when the sorting is complete, indicating that `out_data` is now valid and stable. It will be set to 0 in case of a reset.                                                                                                  |
| `[N*WIDTH-1:0] out_data`| output    | N * WIDTH bits | Output data bus containing the sorted array. This is to be left uninitialized at reset and updated only when sorting a valid input is complete. Valid once `done` is asserted, and maintains previous values until the update from the next sorting operation completes. |

The state machine has `IDLE`, `SORTING`, and `DONE` states. The FSM transitions from `IDLE` to `SORTING` when the start signal is asserted, cycles through the comparisons and swaps, and eventually moves to `DONE` when sorting is complete.

- **Latency and Timing**: Each comparison and potential swap takes one clock cycle. Bubble sort in hardware will, by default, consume multiple cycles, as it effectively simulates the step-by-step iterative nature of the algorithm. The done signal is asserted only after the last pass is complete. Latency is equal to (N)*(N-1)+2 for an array with `N` elements.
  
- **Output**: Once the sorting finishes, the sorted array is presented at the output port. This involves placing the sorted values back onto an output bus.

## **Assertion Details**  
The assertions should verify the following conditions:  
- **Correct sorted output:** The output data `out_data` should contain correctly sorted data after the sorting operation is completed.
- **Stable output:** Ensure that the output data is stable once the sorting operation is completed until the next sorting operation completes and the result is updated. 
- **Correct latency:** Ensure that the `done` is asserted indicating the sorting operation is completed within the expected latency.  

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
