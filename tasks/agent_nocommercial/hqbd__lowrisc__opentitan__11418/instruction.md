## Description
In the SPI Device IP, passthrough mode is not blocked when the IP raises its BUSY status after completing a command that is configured to be uploaded to software. A command-info (`CMD_INFO`) entry can mark an opcode as both `upload` and `busy`. After the external SPI host finishes that transaction and de-asserts chip select (`CSb`), the SPI Device sets BUSY to indicate that software must service the uploaded command. The passthrough path should then be disabled automatically, but it currently remains enabled.

## Expected Behavior
While the SPI Device is operating in passthrough mode, if a completed command with `CMD_INFO.upload = 1` and `CMD_INFO.busy = 1` causes BUSY to become set, the passthrough enable must be de-asserted during the idle period with `CSb` high. The passthrough interface must remain blocked while BUSY is set.

## Actual Behavior
BUSY is set after the matching command completes, but the passthrough enable signal remains asserted. As a result, the SPI Device still leaves the passthrough path enabled even though software is expected to handle the uploaded command.

## Affected Function
The bug affects the SPI Device IP's passthrough gating for BUSY handling, specifically the logic that should disable passthrough when a software-uploaded command leaves the IP busy.

## Trigger Condition
The failure occurs when the SPI Device is already in passthrough mode and the external SPI host sends a command whose `CMD_INFO` entry is valid and sets both `upload` and `busy`. When that SPI transaction completes and `CSb` returns high, BUSY becomes set, but passthrough is not blocked.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
