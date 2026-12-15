Can you add immediate assertions in the RTL design of the `swizzler` module to ensure its correct functionality during simulation? The assertion should cover key aspects of the swizzler’s operation, such as correct mapping of each input bit (`data_in[i]`) to the proper output bit (`data_out[j]`) based on the `MAPPING` parameter. The assertion should display an error message if any output bit does not match its expected value.

---

## **Key Assertions**

### **1. Correct Bit Mapping**
- **Condition**:  
  - For each output bit index `i`, `data_out[i]` must be equal to `data_in[map_idx[i]]` when `map_idx[i]` is within the valid range \([0, N-1]\).  
  - If `map_idx[i]` is out of range, `data_out[i]` should be driven to `0`.
- **Assertion**:  
  - Check that `data_out[i]` matches the expected bit from `data_in` based on `map_idx[i]`.  
  - If there’s a mismatch, display an error message with the expected vs. actual values along with relevant inputs (e.g., `data_in`, `map_idx`).

---

## **Interface**

### **Parameters**
1. `N` : Configurable width of the data path.  
2. `MAPPING` : Parameter array specifying the bit mapping from input to output.

### **Inputs**

1. `data_in [N-1:0]` : Input bus to be swizzled.
2. (Optional) Any other control signals you may wish to include for additional debugging or behavior changes.

### **Outputs**

1. `data_out [N-1:0]` : Output bus that reflects the mapped result.

### **Expected Behavior**  
If the assertion fails, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
