## Description
OpenTitan's RV_PLIC (RISC-V Platform-Level Interrupt Controller) assigns an interrupt source ID to the interrupt source selected for delivery to a target, and software later observes that same numbering through the per-target Claim/Complete register `CC<n>`. In the buggy implementation, the delivered interrupt ID is off by one: if source bit `i` is the selected interrupt, the controller reports ID `i + 1` instead of `i`. This is why software can observe an ID from `CC<n>` that does not line up with the same-numbered `PRIO` (priority), `IP` (interrupt pending), and `IE` (interrupt enable) entries.

## Expected Behavior
When RV_PLIC selects interrupt source `i` for a target, the reported interrupt ID must be exactly `i`. ID `0` must remain reserved to mean "no interrupt".

## Actual Behavior
When a real interrupt source with index `i > 0` is selected, the controller reports `i + 1`. That off-by-one numbering makes the interrupt ID seen by software inconsistent with the source numbering used elsewhere in RV_PLIC.

## Affected Function
This affects the RV_PLIC target-side interrupt arbitration and interrupt ID generation logic.

## Trigger Conditions
The bug appears whenever a nonzero interrupt source is the one selected for delivery to a target, such as when that source is pending, enabled, and wins the target's interrupt selection.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
