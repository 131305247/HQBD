## Description
The affected logic is the `rv_core_ibex` IP's software-triggered recoverable alert register, `SW_ALERT_1` in the pre-fix interface, which is accessed through the TileLink Uncached Lightweight (TL-UL) configuration bus. `SW_ALERT_1` is the software control point for the core's recoverable alert output.

## Expected Behavior
`SW_ALERT_1` should behave as a self-clearing recoverable alert trigger. In the pre-fix interface, the disabled value is `1`, and writing any other value to `SW_ALERT_1.VAL` should generate the recoverable alert and then automatically return the register to the disabled value `1`. Software should not need a separate clear write just to get the register back to its idle state.

## Actual Behavior
After software writes a non-disabled value such as `SW_ALERT_1.VAL = 0`, the register does not return to its disabled value automatically. The triggering value remains visible on readback until software writes `1`, so the recoverable software alert behaves like a sticky condition rather than a self-clearing software event.

## Affected Function
This bug affects the `rv_core_ibex` recoverable software alert path, specifically the software-visible register semantics of `SW_ALERT_1` and the recoverable alert it drives.

## Trigger Condition
Reset the core, then issue a TL-UL write of a non-disabled value to `SW_ALERT_1` through the `rv_core_ibex` configuration interface. A concrete example is writing `0` to `SW_ALERT_1.VAL` and then reading the same register back after the alert has been generated: the register still reports the trigger value instead of returning to the disabled value `1`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
