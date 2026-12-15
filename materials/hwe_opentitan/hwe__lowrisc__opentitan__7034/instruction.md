## Description
The affected logic is the Power Manager (`pwrmgr`) fast clock-domain finite state machine that handles software-requested entry into low power and drives the `low_power_o` status signal to always-on logic.

## Trigger Conditions
A low-power entry attempt starts when software sets `CONTROL.LOW_POWER_HINT` and the CPU sleep indication from wait-for-interrupt (WFI) is sampled. The failure occurs when that entry sequence reaches `FastPwrStateNvmIdleChk` while the Flash Controller is still busy, so the transition is aborted instead of completing low-power entry.

## Expected Behavior
If the low-power entry attempt is aborted in `FastPwrStateNvmIdleChk`, the system must resume normal active execution with `low_power_o` deasserted. `low_power_o` must only remain asserted for a low-power transition that actually completes.

## Actual Behavior
`low_power_o` is asserted during the attempted entry, but when the Flash Controller busy condition aborts the transition, the system resumes execution without clearing `low_power_o`. The signal therefore remains high even though the device never entered low power.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
