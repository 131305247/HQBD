## Description
The OpenTitan Advanced Encryption Standard (AES) IP has a control-register bug in its register interface. In manual-start mode, software starts a block by writing `TRIGGER.START`. After that block has already begun and the AES unit is no longer idle, software can still write a new value to the control register (`CTRL`), and fields such as `MODE` or `KEY_LEN` can affect the block that is already in flight.

## Expected Behavior
The control configuration for one AES block must be fixed when that block is started. Once the AES unit has left the idle state, any software write to `CTRL` must be ignored completely: it must not change the block that is currently running, and it must not become the active configuration for a later block unless software writes `CTRL` again after the AES unit returns to idle. A block started with a particular mode and key length must finish with that same mode and key length.

## Actual Behavior
A `CTRL` write performed while the AES unit is busy is not reliably ignored. If software changes `MODE` or `KEY_LEN` after `TRIGGER.START` has launched a block, the in-flight encryption or decryption can use the wrong control settings and produce output that does not match the result expected from the original configuration.

## Trigger Condition
The bug is triggered in the AES IP `CTRL` register handling when `CTRL.MANUAL_START_TRIGGER` is enabled, a block is started through `TRIGGER.START`, the AES unit has already left the idle state, and software writes different control values before the current block completes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
