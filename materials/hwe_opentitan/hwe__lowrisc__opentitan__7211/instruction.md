## Description
OpenTitan's Life Cycle Controller (`lc_ctrl`) IP derives software access permissions for the isolated flash partition from the device life cycle state. In the current behavior, when the device is in the development state (`DEV`), software can still read that partition. This is a problem because the isolated flash partition is used to hold manufacturing data that may be written before the device enters production, and those contents are supposed to remain secret until the device reaches a production life cycle state.

## Expected Behavior
When the device is in the `DEV` life cycle state, the isolated flash partition must remain writable for provisioning but must not be software-readable. This restriction should apply only to software read access for that partition: normal development-state debug and provisioning behavior should otherwise remain available. Software read access to the isolated flash partition should only be enabled once the device enters a production life cycle state such as `PROD` or `PROD_END`.

## Actual Behavior
In the current `lc_ctrl` behavior, the `DEV` life cycle state allows software read access to the isolated flash partition, so data placed there before production can be read back too early.

## Affected Module
The bug is in the `lc_ctrl` IP's life-cycle-based access-permission logic for the isolated flash partition.

## Trigger Condition
The issue is triggered whenever `lc_ctrl` evaluates software access permissions while the device is in the `DEV` life cycle state and software accesses the isolated flash partition. Under that condition, reads are incorrectly allowed even though they should remain blocked until a production state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
