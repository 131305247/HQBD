## Description
The `sram_ctrl` IP (SRAM Controller) exposes two TL-UL (TileLink Uncached Lightweight) device interfaces: a control/status register (CSR) interface and a separate SRAM memory interface. A TL-UL integrity fault seen on the CSR interface is not fed into the same fatal bus-integrity handling path that already exists for the SRAM memory interface.

## Expected Behavior
A fatal TL-UL integrity fault on either `sram_ctrl` device interface should be treated as the same terminal bus-integrity error. The block should set `STATUS.BUS_INTEG_ERROR`, assert the `fatal_error` alert, and enter the terminal local escalation state that blocks subsequent SRAM transactions until reset.

## Actual Behavior
When the integrity fault is injected on the CSR-facing TL-UL interface, `sram_ctrl` does not enter that fatal bus-integrity path. `STATUS.BUS_INTEG_ERROR` is left clear, the `fatal_error` alert is not asserted, and the controller does not enter the same terminal state that is reached when the fault comes from the SRAM memory interface.

## Trigger Condition
The bug is triggered by a malformed TL-UL access with corrupted command or data integrity information on the CSR-facing TL-UL device interface in the two-port `sram_ctrl` design. Integrity faults on the SRAM memory interface already take the fatal path; the missing behavior is specifically for the register-facing interface.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
