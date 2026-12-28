## Description
The Clock Manager (`clkmgr`) hardware block exposes a software-visible `jitter_enable` register that controls whether the jittery clock hardening feature is active. This is a security-sensitive control: if it is too easy to turn off, an attacker can weaken the protection. In the buggy design, the jitter-enable control path does not reliably preserve the intended redundant multi-bit encoding for this register, so the exported `jitter_en_o` state can behave as if only a single bit matters.

## Expected Behavior
The `clkmgr` jitter-enable register must honor its redundant multi-bit enable and disable encoding at the software-visible interface. Writing the normal encoded enable value must cause `jitter_en_o` to indicate that jitter is enabled, and writing the normal encoded disable value must cause `jitter_en_o` to indicate that jitter is disabled. Disabling jitter should require the intended encoded disable value, not a single-bit corruption of the control state.

## Actual Behavior
With the buggy implementation, writing the register with its normal encoded enable or encoded disable value can produce the wrong `jitter_en_o` result. That breaks the intended enable and disable semantics for this security-critical control and makes it easier than intended to disable the jittery clock hardening feature.

## Trigger Condition
The bug appears when software accesses the Clock Manager `jitter_enable` register using the control's normal redundant encoded enable and disable values. After those writes, the observed `jitter_en_o` output may not match the intended jitter-on or jitter-off state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
