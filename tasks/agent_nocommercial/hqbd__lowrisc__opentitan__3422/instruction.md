## Description
The OpenTitan primitive interrupt generator `prim_intr_hw` currently drives its outgoing interrupt output `intr_o` directly from the interrupt state and interrupt enable inputs. The affected functionality is the `prim_intr_hw` output stage that turns a peripheral's interrupt state bit and enable bit into the exported hardware interrupt line.

## Expected Behavior
`intr_o` should be a registered output of `prim_intr_hw`, updated only on the rising edge of the primitive clock after reset is released. If an interrupt becomes pending while its enable is already set between two clock edges, `intr_o` must remain low until the next rising edge and assert there. If the pending interrupt state is cleared between two clock edges, `intr_o` must remain high until the next rising edge and deassert there.

## Actual Behavior
`intr_o` behaves as a combinational AND of the interrupt state and interrupt enable signals. As a result, when the pending interrupt state changes between clock edges while the interrupt is enabled, `intr_o` asserts or deasserts immediately in the same cycle instead of waiting for the next clock edge.

## Trigger Condition
This occurs in `prim_intr_hw` after reset when the interrupt state changes between clock edges while the corresponding interrupt enable is already asserted.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
