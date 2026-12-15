## Description
The bug is in the OpenTitan Key Manager (`keymgr`) hardware block's alert interface. `keymgr` exposes two named alerts: the recoverable operation alert `recov_operation_err` and the fatal fault alert `fatal_fault_err`. These names are assigned to the wrong alert output indexes, so the named alert order does not match the physical alert outputs.

## Expected Behavior
`recov_operation_err` must be connected to the first `keymgr` alert output (alert index 0), and `fatal_fault_err` must be connected to the second `keymgr` alert output (alert index 1). When software writes the `recov_operation_err` bit in the `ALERT_TEST` register, only the recovery alert output should assert and the fatal alert output must remain deasserted.

## Actual Behavior
The two `keymgr` alert indexes are reversed. Forcing `recov_operation_err` through the `ALERT_TEST` register can assert alert index 1, which is the fatal alert output, while alert index 0 does not assert.

## Affected Function
The affected functionality is the `keymgr` alert definition and wiring, including the mapping between the named alerts in the register interface and the module's two alert outputs.

## Trigger Condition
The mismatch is observable when software forces the recovery alert by setting the `recov_operation_err` bit in the `ALERT_TEST` register.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
