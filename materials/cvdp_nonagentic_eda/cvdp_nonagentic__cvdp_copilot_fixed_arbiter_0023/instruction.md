Can you generate SystemVerilog assertions to validate the behavior and specifications of the `fixed-priority arbiter` module based on the design specifications provided? The module details and design requirements for assertion development are outlined below.

---

## **Design Specifications**
- The arbiter operates **synchronously** on the **positive edge of the clock (`clk`)**.
- It includes an **active-high reset (`reset`)**, which clears the grant signal.
- If **multiple requests** are active, the **lowest indexed request** is granted.
- If **no requests** are active, the `grant` signal remains `0`.
- The **grant output** must be **one-hot encoded** or `0` when no request is active.

## **Inputs and Outputs**
| Signal Name | Direction | Width  | Description                            |
|-------------|-----------|--------|----------------------------------------|
| `clk`       | Input     | 1 bit  | Clock signal (positive edge triggered) |
| `reset`     | Input     | 1 bit  | Active-high reset, clears grant output |
| `req`       | Input     | 8 bits | Request signals (one bit per source)   |
| `grant`     | Output    | 8 bits | Grant signal (one-hot encoded)         |

## **Behavioral Definitions**
- **Reset Behavior:**  
  - When `reset = 1`, `grant` should be `8'b00000000`.
  
- **Grant Logic:**  
  - The **lowest active request bit** (`req[i]`) is granted access (`grant[i] = 1`).
  - If multiple `req[i]` bits are active, the **lowest-indexed** request is selected.
  - If `req = 0`, `grant = 0` (no active request).

- **Priority Scheme:**  
  - `req[0]` has **highest priority**, `req[7]` has **lowest priority**.
  - If `req[3] = 1` and `req[5] = 1`, then `grant[3] = 1` (since `req[3]` has higher priority).

- **One-Hot Encoding:**  
  - `grant` must always have **only one bit set** (`one-hot`) or be `0` when no request is active.

## **Assertion Requirements**
1. **Reset Clears Grant**  
   - When `reset` is asserted, `grant` must be `0`.  

2. **One-Hot or Zero Grant**  
   - `grant` must be **one-hot or zero** at all times.  

3. **Priority Enforcement**  
   - If `req[i] = 1` and `req[i-1] = 0`, then `grant[i] = 1` only if all lower-priority requests (`req[i-1:0]`) are `0`.  

4. **No Grant When No Request**  
   - If `req = 0`, then `grant = 0`.  

## **Summary**
The **Fixed-Priority Arbiter** ensures that the lowest-indexed request is always granted first among multiple requesters. It operates synchronously, with an active-high reset and an 8-bit one-hot encoded grant output. The design must pass rigorous assertions to validate reset behavior, priority enforcement, and one-hot encoding compliance. 

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
