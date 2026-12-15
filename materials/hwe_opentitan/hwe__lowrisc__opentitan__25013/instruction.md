## Description
OpenTitan's Power Manager (`pwrmgr`) controls reset sequencing and decides when the system can resume boot. When `pwrmgr` forwards an internally generated non-power-on reset request to an external SoC (system-on-chip) or platform reset controller, OpenTitan is expected to stay in reset until that external reset has been asserted and then deasserted.

## Expected Behavior
After an internal non-power-on reset request is handed off to the SoC/platform, the `pwrmgr` fast power finite-state machine (FSM) must remain in its reset-wait phase until the corresponding external reset cycle is fully complete. During that interval, `pwrmgr` must keep the system reset request asserted and keep processor instruction fetch disabled both before the external reset is asserted and while the external reset remains asserted. Normal boot may resume only after the external reset is deasserted.

## Actual Behavior
`pwrmgr` can treat the handoff as complete as soon as the original internal reset request clears. If the external reset is asserted later or remains asserted for longer, the FSM can leave the reset-wait phase too early, release the system reset request, and resume boot / processor fetch before the external reset cycle has finished.

## Affected Function
The bug is in the Power Manager (`pwrmgr`) fast power FSM logic that handles non-power-on reset handoff from an internally generated OpenTitan reset request to an externally driven SoC/platform reset.

## Trigger Condition
This occurs for an internally generated non-power-on reset, such as a software reset request, when the request is exported to the SoC/platform and the original internal request clears before the externally driven reset has completed its full assert/deassert cycle.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
