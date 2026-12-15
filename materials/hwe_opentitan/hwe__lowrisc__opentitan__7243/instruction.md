## Description
In the OpenTitan life cycle controller (`lc_ctrl`), a transition to the terminal Scrap state can use the wrong life cycle counter during the second OTP (One-Time Programmable) programming pass. In the reported Return Merchandise Authorization (RMA) to Scrap transition, the controller first issues a counter-programming request for counter value 16, which is the value required for Scrap. During the later state-programming pass, however, the transition logic falls back to the current counter input and requests 8 instead of keeping 16, causing the update to the Scrap state to fail.

## Affected Function
The affected logic is the `lc_ctrl_state_transition` block in the life cycle controller IP, which computes the next life cycle state and next life cycle counter for life cycle transitions.

## Expected Behavior
For a valid RMA-to-Scrap transition, once the earlier counter-programming pass has requested counter value 16 for the Scrap transition, the later state-programming pass must continue to request the Scrap state together with counter value 16. The transition must remain valid in that second pass and must not be rejected because the requested counter falls back to 8.

## Actual Behavior
When the finite state machine (FSM) reaches `TransProgSt` for the state-programming pass, the logic recomputes the next counter from the current counter input and requests 8 instead of 16, so the Scrap state programming step fails even though the transition itself is valid.

## Trigger Condition
This bug occurs in the second OTP programming pass of an RMA-to-Scrap transition, specifically when the FSM is in `TransProgSt` and the current counter input seen by the transition logic is 8 after the earlier counter-programming request.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
