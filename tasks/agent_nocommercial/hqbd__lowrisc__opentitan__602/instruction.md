## Description
The OpenTitan RV_PLIC (RISC-V Platform-Level Interrupt Controller) does not support polling the claim/complete register correctly when a target's interrupt threshold suppresses external interrupt notification. In the buggy behavior, if an interrupt is pending and enabled for a target but its priority is not strictly greater than the target threshold, the target's claim/complete register (`CC0` in the reported case) returns `0` instead of the pending interrupt's ID.

## Expected Behavior
Polling the claim/complete register must not depend on whether the external interrupt output (`irq_o`) is asserted. When software reads a target's claim/complete register, the RV_PLIC must return the ID of the highest-priority interrupt that is both pending and enabled for that target, and it must return `0` only when no enabled pending interrupt exists. The threshold only controls whether `irq_o` is asserted. This behavior must hold regardless of which supported RV_PLIC target arbitration implementation is configured.

## Actual Behavior
When the threshold is high enough to suppress interrupt notification, the claim/complete register is also effectively suppressed. As a result, software polling the claim/complete register cannot observe a pending enabled interrupt unless that interrupt's priority is strictly greater than the threshold.

## Affected Function
This affects the RV_PLIC target-side arbitration and claim/complete selection logic that determines which pending enabled interrupt is exposed through the claim/complete register and whether the external interrupt output is raised for the target.

## Trigger Condition
The bug appears when at least one interrupt source is pending and enabled for a target, but all such pending interrupt priorities are less than or equal to the target threshold. A concrete reproducer is a target with `MAX_PRIO = 7`, interrupt ID 1 pending and enabled with priority `7`, and `threshold = 7`: `irq_o` should remain low, but polling the claim/complete register should still report interrupt ID 1 rather than `0`. If the threshold is then lowered below that priority, `irq_o` should assert while the reported interrupt ID remains 1.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
