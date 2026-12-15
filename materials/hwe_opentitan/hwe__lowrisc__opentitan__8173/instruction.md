## Description
The OpenTitan Alert Handler IP can update its crashdump output (`crashdump_o`) when an alert class reaches a configured escalation phase. The `crashdump_trigger_shadowed` configuration selects that phase; a value of `0` means the crashdump should be captured for Phase0.

## Expected Behavior
When crashdump capture is configured for Phase0, starting escalation should update `crashdump_o` only after the reported class escalation state has become `Phase0`. The captured status for that event must not still show the previous `Idle` state.

## Actual Behavior
The crashdump update can occur one clock cycle too early. With `crashdump_trigger_shadowed = 0`, `crashdump_o` may be captured while the reported class escalation state is still `Idle`, so the crashdump status reflects the pre-escalation state instead of `Phase0`.

## Affected Function
This affects the Alert Handler IP's crashdump capture behavior for escalation-state reporting.

## Trigger Condition
The issue is triggered when an alert class begins escalation while crashdump capture is configured for Phase0 (`crashdump_trigger_shadowed = 0`). In that situation, the crashdump can be updated on the same transition into Phase0, before Phase0 is visible in the reported escalation state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
