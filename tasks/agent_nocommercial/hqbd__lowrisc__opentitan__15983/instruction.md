## Description
In OpenTitan's power manager (pwrmgr), the fast power-state finite-state machine (FSM) keeps track of whether the boot straps have already been sampled during startup. A non-debug-module (NDM) reset can occur after the device has already completed its initial boot sequence, and that reset path should not be treated as a fresh boot for strap sampling.

## Expected Behavior
After a power-on reset (POR) or hardware reset, the pwrmgr fast FSM may issue one strap-sampling request during startup. Once startup has completed and the straps have been sampled, a later NDM reset must preserve that sampled state. When the system comes back from an NDM reset, the FSM must return to active operation without issuing a second strap-sampling request. Re-sampling is only correct for reset types that represent a fresh boot, such as POR or hardware reset.

## Actual Behavior
In the current implementation, if the device boots, performs its initial strap sample, and later receives an NDM reset, the pwrmgr startup flow behaves as though the straps were never sampled. On the restart after the NDM reset, the FSM issues another strap-sampling request, so the straps are sampled a second time even though there was no POR or hardware reset.

## Affected Function
The bug is in the pwrmgr fast power-state FSM logic that tracks the `strap_sampled` state and decides whether to emit the strap-sampling request during startup.

## Trigger Condition
Trigger the bug by completing a normal boot sequence with one strap sample, then asserting an NDM reset. When the system restarts from that NDM reset, the design incorrectly performs strap sampling again instead of preserving the existing sampled state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
