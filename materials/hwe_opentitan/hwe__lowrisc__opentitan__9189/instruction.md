## Description
During early boot, the Power Manager (`pwrmgr`) waits for the ROM Controller (`rom_ctrl`) ROM integrity check result before allowing boot to continue. The `rom_ctrl` interface uses `done` and `good` as MuBi4 signals, meaning 4-bit multi-bit booleans with dedicated valid true and false encodings rather than plain 1-bit flags. In the affected implementation, the `pwrmgr` side can treat these status inputs as asserted even when they carry an invalid MuBi4 pattern.

## Expected Behavior
While `pwrmgr` is in the ROM-check phase, boot must continue only after both `rom_ctrl.done` and `rom_ctrl.good` contain the valid MuBi4 true encoding. If either signal carries any other value, including an invalid pattern such as `4'b0001`, `pwrmgr` must remain in the ROM-check phase and must not proceed to normal active boot.

## Actual Behavior
If `rom_ctrl.done` and `rom_ctrl.good` are driven with an invalid non-zero MuBi4 pattern such as `4'b0001` during the ROM-check phase, `pwrmgr` can interpret them as asserted and continue booting as if the ROM integrity check had completed successfully.

## Affected Function
This affects the Power Manager (`pwrmgr`) side of the early-boot ROM integrity check handshake with the ROM Controller (`rom_ctrl`), specifically the logic that decides whether the ROM check has completed successfully and whether boot may leave the ROM-check phase.

## Trigger Condition
The failure is triggered during power-up after `pwrmgr` reaches the ROM-check phase and the `rom_ctrl` status interface presents invalid non-zero MuBi4 values on both `done` and `good`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
