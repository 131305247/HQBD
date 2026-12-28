## Description
The Alert Handler IP block exposes a `crashdump` snapshot so software and hardware can inspect the alert causes and escalation state that were present when an alert class reached its configured crashdump trigger phase. OpenTitan groups alerts into four classes (A-D), and software clears a clearable class by writing the corresponding `class*_clr_shadowed` register.

## Expected Behavior
After the Alert Handler has latched a `crashdump` for one escalation event, clearing a different alert class that has not escalated must not re-arm crashdump capture. If another class escalates later, the exported `crashdump` must still report the original snapshot from the first escalation event instead of being overwritten by the later one.

## Actual Behavior
Writing `class*_clr_shadowed` for an unrelated class that is still idle can re-arm the crashdump latch. After that happens, a later escalation in another class can overwrite the stored `crashdump`, so the output no longer preserves the first captured escalation snapshot.

## Affected Function
This affects the Alert Handler IP's crashdump latching logic, specifically the logic that decides whether `crashdump` remains frozen after an escalation or starts tracking live state again.

## Trigger Condition
Configure crashdump capture for an early escalation phase such as `Phase0`, let one alert class escalate and latch the snapshot, then clear a different class that has not escalated, and finally trigger a later escalation in another class. In that sequence, the original crashdump should remain unchanged.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
