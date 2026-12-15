## Description
The EDN (Entropy Distribution Network) IP does not cleanly hand control from boot-time request mode back to its normal software command path. After the boot-time sequence finishes, the EDN main state machine reaches `BootDone`; clearing `CTRL.BOOT_REQ_MODE` while keeping the EDN enabled is supposed to exit boot-time request mode and return the block to software-driven operation.

## Expected Behavior
When the boot-time sequence has completed and firmware clears `CTRL.BOOT_REQ_MODE` without disabling the EDN, the EDN main state machine should leave `BootDone`, enter the normal software-port state (`SWPortMode`), and report that the software command interface is ready again so firmware can submit normal post-boot commands through the EDN software port.

## Actual Behavior
After the boot-time sequence completes, clearing `CTRL.BOOT_REQ_MODE` can leave the EDN stuck in `BootDone` instead of transitioning into software-port operation. The software command path therefore does not report ready for normal post-boot commands.

## Affected Function
The affected logic is the EDN main state machine path that handles the handoff from boot-time request mode to the normal software-port mode.

## Trigger Condition
This occurs when the EDN is enabled in boot-time request mode, the configured boot-time sequence runs to completion, firmware clears `CTRL.BOOT_REQ_MODE` while keeping the EDN enabled, and firmware then attempts to use the EDN software command interface.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
