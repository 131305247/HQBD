The module **image_rotate** contains only **sequential logic**. Perform an **area and latency optimization** by focusing on modifying the **sequential logic components** while ensuring that:  

- The optimized design **retains functional equivalence** with the original module.  
- The **interface module must remain unchanged** (i.e., input/output ports should be preserved).  
- The modifications must lead to a **measurable reduction in area**, specifically by **reducing the number of cells used** for logic operations.  
- The **minimum reduction threshold** to be considered an improvement is:  
  - **Cells: Minimum 25% reduction**  
- The **output latency must be reduced by 3 cycles** as part of the optimization.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
