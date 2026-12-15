## Description
In the OpenTitan Alert Handler hardware block, each alert class has an accumulation counter and a per-class escalation timer. When the accumulation counter reaches its programmed threshold, the timer starts escalation for that class. Software can clear a class through the `class_clr` register. The bug is in the Alert Handler per-class escalation timer on the accumulation-trigger path: if `class_clr` is asserted in the same cycle that the accumulation counter reaches its threshold, the clear does not take priority.

## Expected Behavior
For a class whose escalation timer is currently in its idle state (`Idle`), asserting `class_clr` in the same cycle as the threshold-crossing accumulation event must cancel that escalation start. After that cycle, the timer must remain in `Idle`, the escalation count must stay at zero, and the class must not enter the first escalation phase (`Phase0`) because of that accumulation event.

## Actual Behavior
When `class_clr` and the threshold-crossing accumulation event happen in the same cycle, the accumulation counter is cleared on the following cycle, but the escalation timer still treats the event as a valid trigger and enters escalation. As a result, software can observe the class being cleared while the same class still proceeds into escalation.

## Trigger Condition
This occurs in the Alert Handler IP when all of the following are true for the same class: escalation is enabled, the escalation timer is in `Idle`, the accumulation counter reaches its programmed threshold in that cycle, and software asserts `class_clr` in that same cycle. One concrete reproducer is `classc_accum_thresh = 1`, `classc_accum_cnt` changing from 0 to 1, and `classc_clr` asserted in that same cycle.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
