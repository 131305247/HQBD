## Description
`rom_ctrl` arbitrates ROM access between the boot-time ROM integrity checker and the normal ROM bus path. While the checker owns this ROM mux, the ROM request output must only be asserted when the checker is actually issuing a ROM read.

## Expected Behavior
When the checker-selected path is active, the muxed ROM request output must remain low during reset and must stay low after reset until the checker asserts a real read request. Once the checker does assert a read request, the ROM request output must assert as well. After control switches to the normal ROM bus path, the ROM request output must continue to reflect bus requests. This matters because the ROM macrocell has no reset input and must not be spuriously activated.

## Actual Behavior
The checker-selected ROM path can drive the ROM request output high even when the checker has not yet issued a read request. This can produce unintended ROM activations during reset and in the first cycle(s) after reset deassertion, before the checker starts reading.

## Affected Function
The bug is in the `rom_ctrl` ROM-access arbitration path, specifically the `rom_ctrl_mux` behavior and the checker request signal that feeds it during the boot-time ROM integrity check.

## Trigger Condition
The problem occurs when `rom_ctrl` is still selecting the checker-owned ROM path and the checker has not yet asserted a read request, including while reset is active and immediately after reset release.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
