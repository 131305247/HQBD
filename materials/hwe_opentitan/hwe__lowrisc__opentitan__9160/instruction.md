## Description
The OpenTitan Power Manager (`pwrmgr`) integrates an escalation receiver on a dedicated clock and reset path. At the integration level, `pwrmgr` is responsible for monitoring that local path and turning escalation-network faults into a system-wide hardware reset request.

## Expected Behavior
If the escalation receiver's dedicated clock stops toggling during normal operation, `pwrmgr` must detect that timeout and issue a system-wide hardware reset request instead of remaining in the active state.

## Actual Behavior
The current `pwrmgr` integration does not detect this clock-timeout condition. When the escalation receiver clock is stalled, the chip can remain in the active state and no escalation-driven hardware reset request is generated.

## Affected Function
This bug affects the `pwrmgr` escalation receiver integration, specifically the logic that monitors the receiver's local clock/reset path and raises the escalation reset request.

## Trigger Condition
After reset has been released and the system has reached normal running operation, halt the dedicated escalation clock feeding the escalation receiver so it no longer toggles.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
