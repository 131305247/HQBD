## Description
The UART IP is intended to treat FIFO watermark interrupts as level-sensitive status conditions rather than edge-triggered events. In the failing behavior here, the transmit FIFO watermark interrupt (`tx_watermark`) still acts like an event interrupt, so the interrupt state and interrupt output do not reliably reflect the live TX FIFO watermark condition.

## Expected Behavior
`tx_watermark` should continuously reflect whether the transmit FIFO depth is below the configured transmit watermark threshold. If the TX FIFO starts empty or is cleared, `tx_watermark` should already be asserted. If software writes to clear interrupt state while the TX FIFO remains below the threshold, `tx_watermark` should stay asserted. The interrupt should deassert only after the TX FIFO depth moves back to the non-watermark side of the threshold. `tx_empty` is a separate interrupt and is not the behavior being changed here.

## Actual Behavior
`tx_watermark` behaves like a one-shot or edge/event interrupt. It can be deasserted even while the TX FIFO is still below the configured watermark threshold, and it may only assert again after another threshold crossing occurs.

## Affected Function
The affected functionality is the UART IP's interrupt generation and interrupt-state reporting for the transmit FIFO watermark condition (`tx_watermark`).

## Trigger Condition
The bug appears when UART watermark interrupts are enabled and the TX FIFO is below the configured watermark threshold without a fresh crossing event, especially immediately after the TX FIFO is cleared or after transmission drains the FIFO back below the threshold.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
