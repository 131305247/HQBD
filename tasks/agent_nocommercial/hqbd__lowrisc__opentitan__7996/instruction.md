## Description
In the Alert Handler IP block, the per-class escalation-clear control/status registers (CSRs) are not protected by shadowed-register semantics. In OpenTitan, a shadowed register is only supposed to take effect after two identical writes, so a single transient or glitched bus write must not immediately trigger the protected action.

## Affected Function
The affected logic is the Alert Handler per-class escalation-clear path for the class clear CSRs for Classes A through D, including the clear pulse generated for a class such as Class D.

## Expected Behavior
When a class clear CSR is writable, it should behave like a shadowed register: the first write should only stage the value, and hardware should emit a single class clear pulse only after a second matching write. A single write must not produce the clear pulse.

## Actual Behavior
A single write to a class clear CSR immediately emits the class clear pulse instead of waiting for the second matching write. This weakens the hardening of the escalation-clear path and allows one faulty or glitched write to clear the class early.

## Trigger Condition
The bug appears when software writes one of the Alert Handler class clear CSRs while that register is still writable. The incorrect behavior is already visible on the first write itself; for example, the first write to the Class D clear CSR already generates the clear pulse that should only appear after a completed shadowed write sequence.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
