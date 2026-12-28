## Description
The ADC controller block (`adc_ctrl`) reports several internal conditions through one collated interrupt. Those underlying causes are also recorded in the controller's per-cause interrupt status register, `adc_intr_status`. In the current design, the collated interrupt behaves like an event interrupt with a separately clearable bit in `INTR_STATE`, so software can acknowledge the summary interrupt even though the underlying ADC cause is still pending.

## Expected Behavior
The collated `adc_ctrl` interrupt should behave as a status interrupt. With the collated interrupt enabled, if a one-shot measurement completion has set `adc_intr_status.oneshot` and that status bit has not been cleared, the exported interrupt signal and the collated bit in `INTR_STATE` should stay asserted. Writing `1` to `INTR_STATE` alone must not deassert the interrupt; it should deassert only after the pending cause in `adc_intr_status` is cleared or the collated interrupt is disabled.

## Actual Behavior
In one-shot measurement mode, once a measurement-complete event sets `adc_intr_status.oneshot`, software can write `1` to the collated interrupt bit in `INTR_STATE` and make the exported interrupt drop even though `adc_intr_status.oneshot` is still set. That forces software to clear both the summary interrupt state and the per-cause status for the same logical condition, creating a software-visible race and a lost-notification window.

## Affected Function
The bug is in the ADC controller's collated interrupt path, specifically the interaction between the exported summary interrupt, the collated status reported through `INTR_STATE`, and the underlying cause bits in `adc_intr_status`.

## Trigger Condition
Enable the collated `adc_ctrl` interrupt, configure one-shot measurement mode so the one-shot completion cause can set `adc_intr_status.oneshot`, and let a measurement complete. If software acknowledges the collated interrupt by writing `1` to `INTR_STATE` before clearing `adc_intr_status.oneshot`, the interrupt deasserts even though the one-shot completion cause is still pending.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
