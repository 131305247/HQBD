Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `sorting_engine` module. The assertions should ensure that the module accurately implements the Selection sort algorithm.

## **RTL Design Overview**  

**Selection Sort** is a simple sorting algorithm that repeatedly selects the smallest element from the unsorted portion of an array and places it in its correct position in the sorted portion.

## Algorithm Steps

1. First find the smallest element and swap it with the first element. This way the smallest element is at its correct position.
2. Then find the smallest among the remaining elements (or the second smallest) and swap it with the second element.
3. Keep doing this until all elements are moved to the correct positions.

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

- Assume that all the numbers will be non-negative integers.
- Assume `N` is an even integer greater than 2.
---

### Latency Considerations

Total latency = ((N) * (N - 1)) / 2 + 3*(N-1) + 3
  
- **Output**: Once the sorting finishes, the sorted array is presented at the output port. This involves placing the sorted values back onto an output bus.

### FSM Transitions
- **IDLE:** If `start` is asserted move to the next state `LOAD`.
- **LOAD:** Move to the next state `FIND` at the next clock cycle.
- **FIND:**  Move to the next state `CHECK` at the next clock cycle.
- **CHECK:** Move to the next state `SWAP` if j == N-1.
- **SWAP:** Move to the next state `NEXT` at the next clock cycle.
- **NEXT:** Move to the next state `DONE` if i == N-2 else next state is `FIND`.
- **DONE:** Move to the next state `IDLE` at the next clock cycle.

## **Assertion Details**  
The assertions should verify the following conditions:  
- **Verify all state transitions**
- **Correct assertion and deassertion of `Done` signal:** 
   - When in the IDLE state, the 'done' signal must remain low.  
   - The 'done' output must be asserted only when the state machine is in the DONE state.
   - Whenever 'start' is asserted, the state machine must eventually reach the DONE state
- **Final sorted order in `array` at `DONE`:** Once we enter the `DONE` state, we expect the entire internal array (array[0..N-1]) to be sorted in non-decreasing order.
- **Verify correct operation of `SWAP` state:** In the SWAP state, if a swap is needed then the lowest value element from the unsorted array should be found at the lowest available index (first position of the unsorted section) in the next cycle. 
- **Sorting latency:** The latency for sorting an input should not exceed the expected latency mentioned above.

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
