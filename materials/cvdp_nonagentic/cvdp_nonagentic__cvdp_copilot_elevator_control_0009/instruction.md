Modify the RTL code for the **Elevator Control System** to include an **Overloading Warning** feature that ensures safe elevator operation by detecting and responding to overload conditions. The purpose of this feature is to halt elevator movement when the load exceeds a predefined threshold and prevent further operations until the overload condition is resolved.

## **Support for Overloading Warning:**
- **Input Signal:** Introduce a new input signal `overload_detected`, which is asserted (`1`) when the elevator load exceeds the safe threshold.
- **Output Signal:** Add a new output signal, `overload_warning`, which is asserted (`1`) when the elevator is in an overload condition.
- **FSM Integration:** 
  - Add a new state, `OVERLOAD_HALT`, to halt all operations during overload.
  - Transition to `OVERLOAD_HALT` whenever `overload_detected` is asserted, regardless of the current state.
- **Recovery Logic:** Ensure the system transitions back to `IDLE` and resumes normal operations once `overload_detected` is cleared.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
