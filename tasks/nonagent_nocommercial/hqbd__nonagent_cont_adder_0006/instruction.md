Modify the existing `continuous_adder` RTL code to introduce parameterization for data width and threshold value. Also add a parameter to enable or disable signed arithmetic, allowing the module to handle both signed and unsigned data based on the configuration. 

---

### **Modifications to be Implemented:**

1. **Introduce a New Parameter:**

   - **Parameter to Add:**
     - **`DATA_WIDTH`**:
       - **Default Value**: 32
       - **Usage**: Determines the width of `data_in`, `sum_out`, and internal registers.
     - **`THRESHOLD_VALUE`**: 
       - **Default Value**: 100
       - **Usage**: Used in the threshold comparison to decide when to output `sum_out`.
     - **`SIGNED_INPUTS`**: Enables or disables signed arithmetic in the module.
       - **Default Value**: `1` (where `1` enables signed inputs, and `0` maintains unsigned behavior)
       - **Usage**: Determines whether the `data_in`, `sum_out`, and internal signals are treated as signed or unsigned.


2. **Adjust Arithmetic Operations:**

   - **Accumulator Update:**
     - Ensure that the addition operation for updating internal accumulator, correctly handles signed arithmetic when `SIGNED_INPUTS` is enabled.

3. **Modify Threshold Comparison:**

   - **Adjust Threshold Checks for Signed Values:**
     - When `SIGNED_INPUTS` is enabled, the threshold comparison must account for both positive and negative thresholds.
     - **Threshold Conditions:**
       - Check if the accumulated sum is greater than or equal to `THRESHOLD_VALUE` **or** less than or equal to the negative of `THRESHOLD_VALUE`.

#### Constraint:
1. *When `SIGNED_INPUTS` = 0* 
   - `THRESHOLD_VALUE` should always be less than 2<sup>`DATA_WIDTH`</sup>.
   - The `data_in` can take a maximum value of 2<sup>`DATA_WIDTH`</sup>-`THRESHOLD_VALUE`. This prevents any overflow in the accumulated sum.
2. *When `SIGNED_INPUTS` = 1*
   - `THRESHOLD_VALUE` should always be less than 2<sup>`DATA_WIDTH-1`</sup>.
   - The `data_in` can take a maximum value of 2<sup>`DATA_WIDTH-1`</sup>-`THRESHOLD_VALUE` and a minimum value of -2<sup>`DATA_WIDTH-1`</sup>+`THRESHOLD_VALUE`. This prevents any overflow in the accumulated sum.

**Example:**

Consider the following sequence of input data and control signals over several clock cycles for the parameters:
`DATA_WIDTH ` = 8
`THRESHOLD_VALUE ` = 100
`SIGNED_INPUTS ` = 1

| Clock Cycle | `data_in` (8-bit) | `data_valid`  | Accumulated Sum | `sum_out` | `sum_ready` |
|-------------|--------------------|--------------|-----------------|-----------|-------------|
| 1           | 20                 | 1            | 20              | 0         | 0           |
| 2           | 50                 | 1            | 70              | 0         | 0           |
| 3           | 40                 | 1            | 110            | 110       | 1           |
| 4           | 25                 | 1            | 25              | 110         | 0           |
| 5           | -60                | 1            | -35            | 110         | 0           |
| 6           | -80                | 1            | -115          | -115    | 1           |
| 7           | 0                  | 1            | 0               | -115         | 0           |
| 8           | 99                 | 1            | 0               | -115        | 0           |
| 9           | 0                  | 1            | 0               | -115         | 0           |
| 10          | 156                | 1            | 0               | 255       | 1           |
| 11          | 0                  | 0            | 0               | 255         | 0           |

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
