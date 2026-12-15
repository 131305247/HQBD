## Description
The OpenTitan ROM Controller (`rom_ctrl`) performs a boot-time integrity check by reading ROM words in order and presenting them to KMAC (Keccak Message Authentication Code). The affected functionality is the `rom_ctrl_counter` / ROM-address generation path that drives `rom_addr_o` for this ROM-to-KMAC stream.

## Expected Behavior
When a ROM word is already valid and KMAC accepts it by asserting ready, `rom_addr_o` must advance to the next sequential ROM word in that same cycle so the next ROM fetch starts immediately. In particular, if the first pending word is at address 0 and KMAC changes from not ready to ready, `rom_addr_o` must become 1 immediately rather than remaining at 0 for an extra cycle.

## Actual Behavior
After KMAC applies back-pressure and then becomes ready again, the ROM Controller keeps `rom_addr_o` on the previous address for one extra cycle. In the reset-start case, address 0 is presented for an extra cycle when KMAC first accepts data, so the first ROM word is fetched twice instead of the read stream advancing immediately to the next word.

## Trigger Condition
This bug is triggered while `rom_ctrl` is streaming ROM contents to KMAC and KMAC temporarily deasserts ready while a valid ROM word is pending, then reasserts ready. A concrete edge case is immediately after reset release: the first ROM word is pending at address 0, KMAC is initially not ready, and then KMAC asserts ready.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
