The `sorting_engine` module is designed to arrange the elements of the input array in ascending order, such that the smallest element is at index 0 and the largest element is at index N−1. It uses the bubble sort algorithm to sort the input array.

Bubble sort is a straightforward sorting algorithm that works by repeatedly comparing adjacent elements in an array and swapping them if they are out of order. Through multiple passes over the array, larger values "bubble" up toward the end of the array, while smaller values move toward the beginning. Eventually, after enough passes, the entire array becomes sorted. For this implementation perform (N)*(N-1) passes to sort the array of N elements. 

Perform an **area optimization** by focusing on modifying the combinational logic and sequential logic. Ensure that:

- The optimized design retains **functional equivalence** and **latency** as the original module.
- The interface module should remain the same.
- The modifications lead to a measurable **reduction in area**, specifically in **wires** and **cells**.
- The minimum reduction threshold must be **28%** to be considered an improvement for wires and **31%** for cells.  


## Additional Requirements

- The synthesis report will be parsed to validate the optimization. Before running synthesis, provide the target values for the optimization.
- After synthesis, compare the reported values against the target values.
- A simulation will also be run to validate the internal logic and ensure that the design's functionality is preserved.
- For **code review**, always ensure a simulation is run, and the synthesis results are reviewed for accuracy.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
