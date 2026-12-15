## Description
OpenTitan's reset manager (`rstmgr`) stores alert and CPU crash-dump information in the `alert_info` and `cpu_info` control/status registers (CSRs) when capture is enabled through the `alert_info_ctrl.en` and `cpu_info_ctrl.en` bits. These enable bits are intended to act like a one-shot arm for reset-driven diagnostic capture.

## Expected Behavior
If alert and CPU crash-dump capture is enabled and the chip takes either a reset caused by low-power exit or a non-debug-module (NDM) reset, `reset_info` should report that reset cause, the captured `alert_info` and `cpu_info` contents should reflect the sampled dump values for that reset, and both enable bits should remain set after the reset. A hardware reset request is the reset cause that should consume the one-shot arm: after a hardware-reset capture, `alert_info_ctrl.en` and `cpu_info_ctrl.en` should clear until software re-enables them.

## Actual Behavior
The implementation clears `alert_info_ctrl.en` and `cpu_info_ctrl.en` after any crash-info capture, including captures triggered by low-power-exit resets and NDM resets. That makes those resets consume the one-shot arm, so later resets cannot capture new alert or CPU crash information until software rewrites the enable bits.

## Affected Module
This bug is in the reset manager (`rstmgr`) alert and CPU crash-dump capture control, specifically the logic that decides when `alert_info_ctrl.en` and `cpu_info_ctrl.en` are cleared.

## Trigger Condition
Enable alert and CPU crash-dump capture, then trigger either a low-power-exit reset or an NDM reset. After that reset completes, the bug appears if `alert_info_ctrl.en` and `cpu_info_ctrl.en` have been cleared instead of remaining enabled.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
