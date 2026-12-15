## Description
The affected logic is the OpenTitan Key Manager (`keymgr`) KMAC (Keccak Message Authentication Code) command-selection path. `Advance`, `Generate ID`, and `Generate Output` operations are driven by internal command-enable signals that are expected to be mutually exclusive; if multiple enables are asserted together, keymgr must treat that as an invalid command fault.

## Expected Behavior
A multi-hot command-enable fault must be latched as soon as it occurs, even if it lasts for only a single clock cycle while a KMAC-backed operation is already in progress. Once such a fault occurs, keymgr must report a fatal fault alert and enter its terminal `StDisabled` state rather than completing the operation normally.

## Actual Behavior
The invalid-command check is only combinational. If the command-enable signals become multi-hot briefly in the middle of a KMAC-backed operation and return to a legal value before the KMAC transaction finishes, the fault is lost. In that case keymgr does not report the fatal fault and can remain operational instead of transitioning to `StDisabled`.

## Trigger Condition
This occurs when a transient hardware fault or glitch makes more than one internal keymgr KMAC command enable active at the same time during an in-flight KMAC-backed command. A concrete affected scenario is an `Advance` command issued after keymgr has already reached the Initialized (`StInit`) working state, followed by a one-cycle multi-hot condition on the internal command enables before the KMAC operation completes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
