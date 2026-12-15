The existing `sorting_engine` module implements the sorting of an unsigned integer array using a bubble sorting algorithm by repeatedly swapping adjacent elements if they are in the wrong order until the list is sorted. This process continues in multiple passes through the list, with each pass moving the largest unsorted element to its correct position at the end. Modify the code to implement the sorting using insertion sort algorithm. 

Insertion sort iterates, consuming one input element each repetition, and grows a sorted output list. At each iteration, insertion sort removes one element from the input data, finds the location it belongs within the sorted list, and inserts it there. It repeats until no input elements remain. Sorting is typically done in-place, by iterating up the array, and growing the sorted list behind it. At each array-position, it checks the value there against the largest value in the sorted list (which happens to be next to it, in the previous array-position checked). If larger, it leaves the element in place and moves to the next. If smaller, it finds the correct position within the sorted list, shifts all the larger values up to make a space, and inserts into that correct position. The resulting array after k iterations has the property where the first k + 1 entries are sorted ("+1" because the first entry is skipped).

- The reset behavior and constraints of the existing `sorting_engine` module should still be valid.
- Retain the original module (`sorting_engine`) port list interface.
- Retain the behavior where sorting arranges the elements of the array in ascending order, such that the smallest element is at index 0 and the largest element is at index N−1.
- The `SORTING` state in the FSM should implement the main logic of the insertion sort algorithm using a case statement within this `SORTING` state.

**Latency considerations**
Latency for every input pair can vary and the latency distribution should be as described below:
- 1 clock cycle to set up the start conditions after the `start` is asserted high.
- Following will occur for every element in the array:
   - 1 clock cycle to access the element in the array to be sorted.
   - Every shift operation (till the correct spot is found for that element) will take 1 clock cycle.
   - 1 clock cycle to detect iterations for that element is complete.
   - Inserting the element at the spot found will take 1 clock cycle.
- 1 clock cycle to detect that all elements are sorted.
- 1 clock cycle to output the sorted array and assert the `done` signal.

Example: 
- `in_data` = `[0,1,2,3]`
- `out_data` = `[3,2,1,0]`
- Latency= 18 clock cycles

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
