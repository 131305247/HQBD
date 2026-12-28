The `sorting_engine` module is designed to arrange the elements of the input array in ascending order, such that the smallest element is at index 0 and the largest element is at index N−1. It uses the Insertion sort algorithm to sort the input array.

Insertion sort iterates, consuming one input element each repetition, and grows a sorted output list. At each iteration, insertion sort removes one element from the input data, finds the location it belongs within the sorted list, and inserts it there. It repeats until no input elements remain. Sorting is typically done in-place, by iterating up the array, and growing the sorted list behind it. At each array-position, it checks the value there against the largest value in the sorted list (which happens to be next to it, in the previous array-position checked). If larger, it leaves the element in place and moves to the next. If smaller, it finds the correct position within the sorted list, shifts all the larger values up to make a space, and inserts into that correct position. The resulting array after k iterations has the property where the first k + 1 entries are sorted ("+1" because the first entry is skipped).


Perform an **area optimization** by focusing on modifying the combinational logic and sequential logic. Ensure that:

- The optimized design retains **functional equivalence** and **latency** as the original module.
- The interface module should remain the same.
- The modifications lead to a measurable **reduction in area**, specifically in **wires** and **cells**.
- The minimum reduction threshold must be **25%** to be considered an improvement for wires and **23%** for cells.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
