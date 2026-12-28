Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `sorting_engine` module. The assertions should ensure that the module accurately implements the Insertion sort algorithm.

## **RTL Design Overview**  
`sorting_engine` receives an array of unsigned integers as input, sorts them using the Insertion sort algorithm, and then provides the sorted array as output. The module is driven by a clock, has a reset mechanism, and provides a control signal to indicate when sorting is complete. Sorting arranges the elements of the array in ascending order, such that the smallest element is at index 0 and the largest element is at index N−1.

Insertion sort iterates, consuming one input element each repetition, and grows a sorted output subarray. At each iteration, insertion sort removes one element from the input data, finds the location it belongs within the sorted subarray, and inserts it there. It repeats until no input elements remain. Sorting is typically done in-place, by iterating up the array, and growing the sorted subarray behind it. At each array-position, it checks the value there against the largest value in the sorted subarray (which happens to be next to it, in the previous array-position checked). If larger, it leaves the element in place and moves to the next. If smaller, it finds the correct position within the sorted subarray, shifts all the larger values up to make a space, and inserts into that correct position. The resulting array after k iterations has the property where the first k + 1 entries are sorted ("+1" because the first entry is skipped).


### **Key Components of the Module**       

**Parameters**
- `N`  (default is 8, greater than 0): Number of elements to sort
- `WIDTH`(default is 8, greater than 0): Bit-width of each input element

**Port List**
| Port Name               | Direction | Width          | Description                                                                                                                                                                                                                                                              |
|-------------------------|-----------|----------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `clk`                   | input     | 1 bit          | Main clock input. All operations occur on the rising edge of this signal.                                                                                                                                                                                                |
| `rst`                   | input     | 1 bit          | Active high, asynchronous reset. When asserted, resets the internal state machine and registers to their initial states.                                                                                                                                                 |
| `start`                 | input     | 1 bit          | Active high, pulse start signal to indicate that the input data is valid and that sorting should begin on the next clock cycle.                                                                                                                                          |
| `in_data`               | input     | N * WIDTH bits | Input data bus containing the entire unsorted array. Each element has WIDTH bits, and there are N elements.                                                                                                                                                              |
| `done`                  | output    | 1 bit          | Active high pulse, asserted for 1 clock cycle when the sorting is complete, indicating that `out_data` is now valid and stable. It will be set to 0 in case of a reset.                                                                                                  |
| `out_data`              | output    | N * WIDTH bits | Output data bus containing the sorted array. This is to be left uninitialized at reset and updated only when sorting a valid input is complete. Valid once `done` is asserted, and maintains previous values until the update from the next sorting operation completes. |

The state machine has `IDLE`, `SORTING`, and `DONE` states. The FSM transitions from `IDLE` to `SORTING` when the start signal is asserted, cycles through the comparisons and swaps, and eventually moves to `DONE` when sorting is complete.

- **Latency and timing**: Latency for every input pair can vary and the latency distribution should be as described below:
   - 1 clock cycle to set up the start conditions after the `start` is asserted high.
   - Following will occur for every element in the array:
      - 1 clock cycle to access the element in the array to be sorted.
      - Every shift operation (till the correct spot is found for that element) will take 1 clock cycle.
      - 1 clock cycle to detect iterations for that element is complete.
      - Inserting the element at the spot found will take 1 clock cycle.
   - 1 clock cycle to detect that all elements are sorted.
   - 1 clock cycle to output the sorted array and assert the `done` signal.
  
- **Output**: Once the sorting finishes, the sorted array is presented at the output port. This involves placing the sorted values back onto an output bus.

## **Assertion Details**  
The assertions should verify the following conditions:  
- **Final sorted order in `array` at `DONE`:** Once we enter the `DONE` state, we expect the entire internal array (array[0..N-1]) to be sorted in non-decreasing order.
- **Partial array sorted after each iteration:** In insertion sort, after completing an iteration, the sub-array should be sorted.
- **No out-of-bounds write on `array[j+1]`:** During `insert_phase` 1 and 2, ensure `j+1` stays within `[0..N-1]`.
- **If `j < 0`, then transition to phase 2 next cycle:** In insertion sort, once `j` drops below 0, the design should transition to `insert_phase` 2 (where we insert the key) immediately on the next cycle.
- **Once `i == N`, next state must be `DONE`** in `SORTING`, if `i == N`, we expect the design to move to `DONE` next cycle.
- **`key` must stay stable during phase 1 shifting and phase 2:** In insertion sort, `key` is loaded in `insert_phase` 0 and should not change while we are shifting elements in `insert_phase` 1 and 2. This ensures we don’t lose the value to be inserted.
- **`out_data` must remain stable except in `DONE`:**  Ensure that while not in `DONE`, `out_data` never changes.
- **`i` never decrements:**  `i` only increments. We ensure it does not accidentally go backward or reset to an unexpected value (except via the `rst` condition)
- **Shift-then-insert mechanism:** Whenever we remain in `insert_phase` 1 (shifting) and `array[j] > key`, we expect the next cycle to see `array[j+1]` updated with `array[j]`. This ensures the shift is indeed happening. 

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
