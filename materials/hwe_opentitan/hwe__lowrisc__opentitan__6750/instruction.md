## Description
The OpenTitan Alert Handler is the hardware block that collects alerts and, for each alert class, uses an escalation timer finite-state machine (FSM) to decide when escalation outputs must be asserted. The escalation timer for a configured alert class is not hardened against illegal FSM state corruption. If a glitch or fault-injection event drives that FSM into an encoding outside its valid states, the class can remain in a non-fail-safe state instead of immediately treating the corruption as an internal fault.

## Expected Behavior
For any enabled alert class, corruption of the escalation timer FSM into an illegal state must be handled as a terminal fault of that class, even if no normal accumulation threshold or interrupt-timeout event has occurred yet. The affected class must report the visible `FsmError` class state, and all escalation actions for that class must be triggered rather than leaving the class in `Idle` or normal timeout/phase sequencing.

## Actual Behavior
If the escalation timer FSM for an enabled class is forced into an invalid encoding, the Alert Handler does not reliably enter a terminal error response for that class. The class state can fail to indicate `FsmError`, and not all escalation actions for the class are triggered.

## Affected Function
This affects the Alert Handler alert-class escalation timer FSM and the visible class-state reporting associated with escalation handling.

## Trigger Condition
The issue appears when an alert class has been configured and enabled, and the corresponding escalation timer FSM is corrupted into an illegal state encoding, including corruption that happens before any normal accumulation-triggered or timeout-triggered escalation occurs.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
