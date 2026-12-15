## Description
OpenTitan's `prim_esc_receiver` primitive decodes a differential escalation input from `prim_esc_sender` and also participates in the ping mechanism that checks whether the escalation channel is intact. The affected behavior is the receiver-side local escalation output (`esc_en_o` in the buggy implementation).

## Expected Behavior
If the incoming differential escalation pair `esc_tx_i.esc_p` / `esc_tx_i.esc_n` becomes invalid, the receiver must enter local escalation and assert its local escalation output instead of only reporting an integrity error on the response path back to the sender. This also applies to the corner case where the fault is first encountered during a ping used to verify the escalation channel and the sender subsequently treats the failed ping as an escalation condition: the receiver must still assert its local escalation output rather than drop the escalation on the receiver side.

## Actual Behavior
`prim_esc_receiver` detects the invalid same-level differential input and reports the integrity problem on its response path, but it does not assert the local escalation output. As a result, escalation can be lost at the receiver side even though the channel has already been identified as corrupted. In the ping corner case, a ping can fail because of the corrupted input pair and the receiver still does not raise its local escalation output.

## Trigger Condition
The bug is triggered when the `prim_esc_receiver` input differential pair `esc_tx_i.esc_p/n` is driven into an invalid same-level state, for example because one side is stuck and both wires match, during either a direct escalation request or a ping transaction.

## Implementation Constraint
The local escalation output of the affected escalation receiver path should use the exact token `esc_req_o` rather than `esc_en_o`, while still representing the receiver's local escalation request behavior.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
