## Description
The OpenTitan Power Manager (pwrmgr) IP contains an escalation reset receiver that participates in a synchronous escalation sender/receiver protocol with the Alert Handler IP. For this protocol to operate safely, both ends must observe compatible clocking and reset behavior.

## Expected Behavior
The pwrmgr escalation reset receiver must be assignable to the same effective clock and reset/power domain as its corresponding Alert Handler escalation sender. Clock gating, reset assertion, and reset release must not allow one side of this synchronous protocol to advance while the other side is held.

## Actual Behavior
The current pwrmgr design does not provide a way to place its escalation reset receiver on the same clock/reset domain as the Alert Handler escalation sender when that domain differs from pwrmgr's normal clock/reset. In such integrations, delays in clock gating or reset sequencing can drive the synchronous escalation pair out of sync, leading to spurious escalation behavior or a stuck escalation handshake.

## Trigger Condition
The bug appears when pwrmgr is connected to an Alert Handler escalation channel and the escalation receiver is not using the same clock and reset behavior as the Alert Handler sender, especially during clock-gating transitions or reset assertion/deassertion.

## Implementation Constraint
The pwrmgr interface should expose a dedicated escalation-domain clock/reset pair whose identifiers include the exact tokens `clk_esc_i` and `rst_esc_ni`, distinct from the normal pwrmgr clock/reset path.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
