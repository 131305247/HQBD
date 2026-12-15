## Description
`prim_alert_receiver` is the receiver-side primitive for an OpenTitan alert channel. After reset, or when `init_trig_i` requests an alert-channel re-initialization, the channel stays in an initialization handshake before it returns to normal alert and ping traffic. `ping_ok_o` is the receiver's indication that a ping request has completed successfully.

## Expected Behavior
If `ping_req_i` is asserted while the channel is still finishing that initialization handshake and remains asserted until normal operation resumes, the ping request must not be lost. Once initialization completes, the receiver should still complete the ping exchange and assert `ping_ok_o`.

## Actual Behavior
A ping request that overlaps the tail end of alert-channel initialization can be consumed before the channel has fully returned to normal operation. In that case the ping exchange never completes and `ping_ok_o` does not assert, even though `ping_req_i` was issued during initialization.

## Affected Function
This affects ping handling in the `prim_alert_receiver` alert-channel initialization path, especially the transition from initialization back to normal operation.

## Trigger Condition
The failure occurs when `ping_req_i` is asserted while the receiver is still completing alert-channel initialization, especially in the window right after the FSM leaves `InitReq` but before the channel has fully returned to its normal idle state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
