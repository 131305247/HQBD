## Description
The OpenTitan Power Manager (`pwrmgr`) has a clock-domain crossing (CDC) bug in its escalation-reset handling path. The affected function is the logic that takes an escalation-reset request on `esc_rst_tx_i`, transfers it into the slow clock domain, and turns it into the escalation-triggered reset request path that drives the life-cycle reset request output (`rst_lc_req`).

## Expected Behavior
If `pwrmgr` observes an escalation-reset request on `esc_rst_tx_i`, it must capture that request even when the input is only a brief, non-permanent pulse that begins and ends between consecutive slow-clock sampling edges. After the request has been captured, the slow-domain escalation reset request must assert, `rst_lc_req` must assert, and the captured escalation request must remain asserted until reset clears it.

## Actual Behavior
When `esc_rst_tx_i` is only asserted briefly, `pwrmgr` can lose the request while synchronizing it into the slow clock domain. The escalation receiver can observe the pulse, but the slow-domain escalation reset request never asserts, `rst_lc_req` does not assert, and the escalation reset is effectively dropped.

## Affected Function
This affects `pwrmgr`'s escalation-reset CDC and request-latching logic between the escalation input and the slow-domain reset-request path.

## Trigger Condition
The bug is triggered when `esc_rst_tx_i` is a transient pulse asserted for fewer than two slow-clock cycles, so the pulse can occur entirely between slow-clock sampling edges instead of remaining continuously asserted.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
