## Description
OpenTitan's AES IP uses redundant multi-rail control values as a fault-detection mechanism. In the AES cipher-control path, the redundant round counter is OR-combined across rails and then checked for consistency. With the current logic, a fault on the last rail can escape immediate detection: if that rail is corrupted from 0 to 1 while the cipher-control state machine is idle and the true round-counter value is 0, the mismatch is not reported when it occurs.

## Expected Behavior
Whenever the AES cipher-control logic evaluates the redundant round counter, every rail must agree with the final OR-combined counter value. If any rail disagrees, including while the cipher-control state machine is idle, the AES block must treat the condition as an internal fault and raise its fatal fault alert without waiting for later control-flow divergence or for a new AES round to begin.

## Actual Behavior
A mismatch on the last round-counter rail can be missed in the idle state. When that rail is faulted from 0 to 1 while the true counter value is 0, the AES block does not immediately raise its fatal fault alert at the point of corruption. The inconsistency may only become visible later after it perturbs downstream control behavior.

## Affected Function
The affected functionality is the AES IP's cipher-control round-counter redundancy check (`AES_CIPHER.CTR.REDUN`), specifically the consistency check for the OR-combined multi-rail round counter.

## Trigger Condition
The bug is triggered when the AES cipher-control state machine is idle, the redundant round counter's true value is 0, and the last rail of that multi-rail counter is corrupted from 0 to 1.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
