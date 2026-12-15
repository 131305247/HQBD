The original module `moving_average` calculates the 8-sample moving average of a 12-bit input data stream. Enhance its functionality to introduce an additional control feature by adding an `enable` signal, which controls when the filter updates its internal state.
This module should continuously calculate the moving average while the `enable` signal is logic high, and do nothing when it is logic low.

### New Input:  
- **Enable:** 1-bit  

### Functional Changes:

The moving average logic should remain the same but should now only execute when the enable signal is asserted (high). Specifically:
- The new data should be written to the memory only when enable is high.
- The read operation (fetching the oldest data from the memory) should occur only when enable is high.
- The write address should only increment when enable is high.
- The sum should be updated (by adding the new data and subtracting the oldest data) only when enable is high.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
