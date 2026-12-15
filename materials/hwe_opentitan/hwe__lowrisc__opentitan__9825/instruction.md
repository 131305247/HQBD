## Description
`prim_alert_receiver` is the receiver-side primitive for OpenTitan's differential alert and ping handshake. The bug affects how it handles a new `ping_req_i` that arrives during an initialization handshake after `init_trig_i` has already been deasserted but while the state machine is still in `InitAckWait`.

## Expected Behavior
In that boundary window, the receiver must latch the request as a pending ping without toggling the outgoing differential ping pair while initialization is still active. After the initialization handshake finishes and the receiver leaves `InitAckWait`, it must emit exactly one ping request for that queued event, treat the sender's following handshake as the response to that ping, assert `ping_ok_o`, and keep `alert_o` and `integ_fail_o` deasserted for that exchange.

## Actual Behavior
The request can be handled too early while the receiver is still in `InitAckWait`. This can toggle the outgoing differential ping pair during initialization, and the request is not preserved cleanly as a pending ping until initialization finishes. The later sender handshake may then fail to complete as a ping response, so `ping_ok_o` is missed and the exchange can instead be treated as normal alert traffic.

## Trigger Condition
Start an initialization sequence on `prim_alert_receiver`, deassert `init_trig_i`, and then assert `ping_req_i` before the state machine leaves `InitAckWait`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
