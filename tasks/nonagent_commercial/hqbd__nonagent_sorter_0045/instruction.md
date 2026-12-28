Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `sorting_engine` module. The assertions should ensure that the module accurately implements the Brick sort algorithm.

## **RTL Design Overview**  
**Brick Sort** (also known as **Odd-Even Sort**) is a simple comparison-based sorting algorithm that repeatedly alternates between comparing/swapping all “odd-even” index pairs and all “even-odd” index pairs. After each pass of pairwise comparisons, larger elements gradually “bubble” to the right and smaller elements “bubble” to the left, ensuring that enough iterations will fully sort the array. On **even-numbered passes**, the module compares and, if needed, swaps **even-odd** index pairs ((0,1), (2,3)) (compares elements at even-indexed positions with their immediate next neighbors). On **odd-numbered passes**, it compares and, if needed, swaps **odd-even** index pairs ((1,2), (3,4)) (compares elements at odd-indexed positions with their immediate next neighbors). Each pass is processed in multiple clock cycles: each clock cycle steps through the relevant pairs, performing one compare-and-swap per cycle. After finishing \(N\) passes, the array is guaranteed to be sorted.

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
| `done`                  | output    | 1 bit          | Active high signal, asserted when sorting is complete. `done` remains high until start is deasserted (set to 0), at which point it returns to 0.                                                                                                                         |
| `[N*WIDTH-1:0] out_data`| output    | N * WIDTH bits | Output data bus containing the sorted array. This is to be left uninitialized at reset and updated only when sorting a valid input is complete. Valid once `done` is asserted, and maintains previous values until the update from the next sorting operation completes. |

- **Output**: Once the sorting finishes, the sorted array is presented at the output port. This involves placing the sorted values back onto an output bus.
- The brick sort algorithm uses FSM.
- Assume that all the numbers will be non-negative integers.
- Assume `N` is an even integer greater than 2.
---

### Latency Considerations
Total latency = (N * (N - 1)) / 2 + 4
Performs a single compare-and-swap operation per clock cycle (sequential approach):  
- 1 clock cycle for moving from `IDLE` state to `LOAD`.
- **1 clock cycle** to load the data.  
- Performs **\(N\) passes** to completely sort the array.  
  - Each **even-numbered pass** has N/2 comparisons and swaps.  
  - Each **odd-numbered pass** has N/2-1 comparisons and swaps.  
- Each comparison-and-swap takes **1 clock cycle**.
- **1 clock cycle** to transition to `DONE` state from the `SORT`.
- **1 clock cycle** to set the output sorted array and assert the `done` signal after sorting is complete.  

**Latency Example:**  
- \(N = 4\), \(WIDTH = 4\)  
- in_data = [0, 1, 2, 3]
- out_data = [3, 2, 1, 0]  
- **Latency = 10 clock cycles**  

## **Assertion Details**  
The assertions should verify the following conditions:  
- **Final sorted order in `array`:** Once we assert the `done` signal, we expect the entire internal array (array[0..N-1]) to be sorted in non-decreasing order.
- **Sorting latency**: The latency for sorting an input should not exceed the expected latency mentioned above.
- **'done' pulse assertion**:  The 'done' signal should be asserted as a one-cycle pulse if `start` is low. (It is not held high for multiple cycles unless `start` is also asserted)
- **No out-of-bounds pair index access**: Confirm the design never attempts to compare-swap an invalid pair index that would exceed N-1.

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
