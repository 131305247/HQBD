Create a SystemVerilog Assertion (SVA) to verify the arbitration behavior in the `fixed_priority_arbiter` module. The module implements a fixed-priority arbitration policy, where the lowest-indexed request (`req[0]`) has the highest priority, and the highest-indexed request (`req[7]`) has the lowest priority. The arbiter locks the granted request until it is released.

## **Design Specifications**
### **Module Name:** `fixed_priority_arbiter`  

### **Inputs:**
- `clk`: System clock (rising edge).
- `reset`: Active-high reset signal.
- `enable`: Enables the arbitration process.
- `clear`: Clears the current grant when asserted.
- `req [7:0]`: 8-bit request signal where each bit represents a request from a different source.

### **Outputs:**
- `grant [7:0]`: 8-bit grant signal, where only one bit is set high, indicating which request is granted.
- `active_grant [2:0]`: Encodes the granted request index.

## **Expected Behavior**
1. **Single Grant Guarantee**: At any given time, at most one grant bit should be set.
2. **Priority Enforcement**: The request with the lowest index should always be granted when multiple requests are active.
3. **Grant Locking**: Once a request is granted, it remains locked until the corresponding request is deasserted or `clear` is asserted.
4. **Enable Signal Compliance**: If `enable` is deasserted, `grant` must be cleared.
5. **Clear Signal Compliance**: When `clear` is asserted, `grant` must reset to zero.
6. **Grant Consistency**: The `active_grant` index must correctly correspond to the granted request.

## **Assertion Requirements**
- Implement an assertion that verifies only one grant bit is set at any given time.
- Ensure that the granted request follows the fixed-priority scheme.
- Verify that `grant` is cleared when `enable` is de-asserted.
- Check that the `clear` signal properly resets the grant.
- Validate that `active_grant` matches the granted request.

## **Assertion Failure Handling**
Each assertion failure must trigger an error message to aid debugging.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
