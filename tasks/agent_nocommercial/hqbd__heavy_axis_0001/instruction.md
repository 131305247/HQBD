The verification team has reported that the current implementation of the AXI4-Stream switch exhibits system-level packet routing failures due to faulty arbitration and encoding logic across multiple modules. These issues are triggered during port contention scenarios and result in invalid grant decisions, corrupted output signals, and premature packet drops.

You’ll find:

- The switch top-level integration in `/code/src/axis_switch.v`
- Arbitration logic in `/code/src/arbiter.v`
- The priority encoder used for grant resolution in `/code/src/priority_encoder.v`
- Supporting module like `/code/src/axis_register.v`

Task:
Review  `axis_switch.v` , `arbiter.v` and `priority_encoder.v` to identify and fix logic bugs affecting arbitration behavior.

-  `grant_encoded_reg` is incorrectly hardcoded to 1'b1 during clocked updates. This causes the system to ignore actual arbitration outcomes, leading to unpredictable data routing. 

- The corresponding combinational signal `grant_encoded_next` is also set to a constant 1'b1 instead of reflecting the current selected port index. When `ARB_TYPE_ROUND_ROBIN` is enabled and multiple requests are present, the masked grant index computation fails to reflect actual arbitration outcomes, resulting in invalid port routing.

- When `LSB_HIGH_PRIORITY` is enabled, the first stage encoding logic in `priority_encoder.v` fails to properly evaluate which of the two bits in each pair is active. It directly passes the value of the lower bit instead of returning a valid 1-bit encoded priority.

- In `axis_switch.v`, the `m_axis_tlast_mux` signal is incorrectly tied to a fixed input port regardless of the actual grant. This results in corrupted stream termination signaling and causes premature or missing packet boundaries.

Could you analyze the RTL across these three modules and implement the necessary fixes to restore arbitration, priority selection, and valid packet routing behavior?

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
