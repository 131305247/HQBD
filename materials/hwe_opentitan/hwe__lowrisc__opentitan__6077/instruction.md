## Description
The bug is in the OpenTitan OTP (One-Time Programmable) controller's response to a fatal check error. The controller contains multiple partition controllers and internal finite state machines (FSMs) that keep buffered partition data on hardware-facing outputs. When one partition check or internal OTP FSM detects a fatal condition, the design raises a fatal alert, but the fatal condition is not propagated across the rest of the controller.

## Affected Function
The affected functionality is the OTP controller's block-wide fatal-error handling across partition controllers and internal FSMs, especially the invalidation of buffered hardware outputs derived from OTP partitions.

## Expected Behavior
If a background OTP partition check fails and raises `fatal_check_error`, the OTP controller should force all relevant partition controllers and internal FSMs into their terminal error state as part of its local fatal-error response. Buffered hardware outputs that expose partition contents should then stop reporting valid data and return to their RTL-default invalid state, rather than remaining valid until some later external escalation occurs.

## Actual Behavior
A background check failure can raise `fatal_check_error` while only the faulting FSM moves to its terminal error state. Other partition controllers can keep running, and buffered outputs carrying OTP-derived hardware configuration or life cycle data can remain valid even though the fatal alert has already been raised.

## Trigger Condition
This occurs when a background OTP check fails in one partition or internal FSM before any external escalation arrives. A representative case is a check timeout: the controller raises `fatal_check_error`, but not all buffered hardware outputs are invalidated.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
