Modify the existing `priority_encoder_8x3` module to a module named `priority_encoder` to support encoding of a parameterized input, allowing it to handle an input of given width `N` and produce the corresponding output with a width `M = log2(N)`.

Using the parameterized `priority_encoder`, implement a `cascaded_encoder` module that is efficient in handling large input sizes by dividing the input into smaller segments (upper and lower halves). Retain the behavior where the Most Significant Bit (MSB) of the input has the highest priority and the Least Significant Bit (LSB) of the input has the lowest priority.

### **Modified `priority_encoder` Module**
- **Inputs**: `input_signal [N-1:0]` - `N`-bit wide input signal to be encoded
- **Outputs**: `out [M-1:0]` - `M` bit wide output vectorr that represents the index of the highest-priority active input
- **Behavior**:
  - Parameterized with `N` (input width) and `M`=`log2(N)`(output width).
  - Outputs the index of the first active input or defaults to `0` if no inputs are active.

### **New `cascaded_encoder` Module**
- **Inputs**: `input_signal [N-1:0]` - `N`-bit wide input signal to be encoded
- **Outputs**: 
    - `out [M-1:0]` - `M` bit wide output vector that represents the index of the highest-priority active input
    - `out_upper_half [M-2:0]` - `M-1` bit wide output vector that represents the index of the highest-priority active input of the most significant half of data
    - `out_lower_half [M-2:0]` - `M-1` bit wide output vector that represents the index of the highest-priority active input of the least significant half of data
- **Behavior**:
  - Processes two halves of `input_signal` using two instances of the parameterized `priority_encoder`.
  - Determines which half contains the first active input.
  - Produces 2 separate outputs representing the index of the highest priority bit in the two halves of input (for debug purposes)
  - Combines the outputs of the two `priority_encoder` instances to produce the final result or defaults to `0` if no inputs are active. Outputs are updated combinationally.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
