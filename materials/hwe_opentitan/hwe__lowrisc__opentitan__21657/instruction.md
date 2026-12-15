## Description
The affected functionality is the KMAC (Keccak Message Authentication Code) IP's `fifo_empty` interrupt and its software-visible `INTR_STATE.fifo_empty` bit. This interrupt reports the empty state of the message FIFO that software uses to feed data into the SHA3 absorb phase.

## Expected Behavior
`fifo_empty` should behave as a status interrupt rather than a one-shot event. `INTR_STATE.fifo_empty` must reflect the current interrupt source level. If the FIFO-empty source is still active, or if the interrupt is still being forced through `INTR_TEST.fifo_empty`, software writes that would acknowledge or clear an event interrupt must not make `INTR_STATE.fifo_empty` drop to 0. The bit should deassert only after the active source is removed.

## Actual Behavior
The design treats `fifo_empty` like an event interrupt. `INTR_STATE.fifo_empty` is latched and can be cleared by software even while the FIFO-empty status or forced interrupt condition remains active, so the register no longer reflects the live hardware state.

## Trigger Condition
The bug appears whenever software relies on `fifo_empty` as a live status signal. A concrete trigger is to force `fifo_empty` through `INTR_TEST`, observe `INTR_STATE.fifo_empty` assert, and then write `INTR_STATE.fifo_empty` to clear it: the bit incorrectly clears even though the source is still asserted.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
