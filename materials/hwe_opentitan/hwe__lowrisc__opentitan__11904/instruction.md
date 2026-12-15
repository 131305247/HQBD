## Description
The ADC Controller has an interrupt clock-domain crossing bug in the path that carries filter-match events from the always-on clock domain into the gated main clock domain.

## Expected Behavior
If an enabled filter-match event occurs while the main ADC interrupt/register clock is gated off, that event must remain pending until the main clock resumes. Repeated pulses from the same filter-match source during the gated interval must not cancel or clear the pending interrupt. Once the main clock is running again, the corresponding ADC interrupt-status bit and the top-level interrupt pending state must both be asserted.

## Actual Behavior
When the same filter-match source pulses multiple times while the main clock is gated, the current synchronization logic can toggle the pending state on each pulse. After an even number of pulses during one gated interval, the ADC Controller can resume with no pending interrupt, even though an enabled filter-match event occurred.

## Affected Function
ADC Controller interrupt handling for filter-match events that are generated in the always-on clock domain but must update interrupt status and interrupt pending state in the gated main clock domain.

## Trigger Condition
This is triggered when the ADC Controller enters a state where the main clock domain is gated but the always-on ADC logic continues running, and the same enabled filter-match interrupt source fires multiple times before the main clock domain is ungated.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
