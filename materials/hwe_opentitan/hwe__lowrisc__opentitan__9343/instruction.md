## Description
The ADC Controller (`adc_ctrl`) finite state machine does not enforce a strict four-phase handshake on the ADC data-valid signal during the one-shot channel sequencing flow. After channel 0 has been sampled, the controller can treat the same still-asserted valid level as progress toward channel 1 instead of waiting for the valid signal to return low before looking for the next sample.

## Expected Behavior
In one-shot mode, `adc_ctrl` must complete only after two distinct ADC samples have been accepted: first a channel 0 sample, then a channel 1 sample. One continuous high period of the ADC data-valid signal may acknowledge only one sample. After capturing channel 0, the controller must wait for the data-valid signal to deassert, and only a later reassertion may be used to capture channel 1 and finish the one-shot conversion.

## Actual Behavior
If the ADC data-valid signal stays high for multiple clock cycles after the channel 0 sample, the FSM can reuse that same assertion as the channel 1 handshake. This can cause the one-shot conversion to finish and return to power-down before a second distinct valid pulse arrives, while channel 1 reuses stale data from the first sample instead of waiting for a new channel 1 sample.

## Trigger Condition
The bug is triggered in one-shot mode when the first sample's data-valid indication remains asserted across the channel 0 to channel 1 handoff, rather than dropping low between the two samples.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
