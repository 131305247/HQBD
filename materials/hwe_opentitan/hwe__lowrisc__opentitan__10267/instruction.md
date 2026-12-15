## Description
The OpenTitan ADC (Analog-to-Digital Converter) controller IP (`adc_ctrl`) does not follow the design-spec semantics of the normal-power (NP) debounce counter (`np_sample_cnt`) when the set of matching enabled filter pairs changes. After each pair of channel samples is evaluated, if the current non-zero filter-match bitmap differs from the previous non-zero filter-match bitmap, the NP debounce sequence must restart for the new bitmap instead of reusing debounce history from the old one.

## Expected Behavior
A debounce-complete result must be reported only after `np_sample_cnt` consecutive evaluations of the same non-zero filter-match bitmap. If the match bitmap changes to a different non-zero value, the accumulated NP debounce count must be cleared and the new bitmap must start a fresh debounce run. This rule also applies when the controller has just moved from low-power (LP) periodic scanning into continuous NP scanning.

## Actual Behavior
When the controller is already accumulating NP debounce history, a later evaluation with a different non-zero filter-match bitmap can inherit the previous count. In that case the ADC controller can report debounce completion too early for the new filter match.

## Trigger Condition
The failure occurs when one filter-match bitmap has already contributed to NP debouncing and a later evaluation produces a different non-zero bitmap before the new bitmap has been debounced for the full configured NP sample count. One concrete failing case is the LP-to-NP path: an LP periodic scan sees one matching filter set, NP scanning begins, and then the match bitmap changes to a different non-zero filter set.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
