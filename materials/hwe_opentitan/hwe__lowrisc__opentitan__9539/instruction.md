## Description
OpenTitan's ROM Controller (`rom_ctrl`) exposes the boot ROM through a TileLink Uncached Lightweight (TL-UL) memory window. Each ROM location stores a 32-bit data word together with ROM integrity / Error Correcting Code (ECC) bits, and TL-UL reads from that window are supposed to forward both pieces of the stored ROM entry.

## Expected Behavior
Once the ROM window is readable, a TL-UL read should return the stored 32-bit ROM word in the response data field and the stored ROM integrity bits in the TL-UL response integrity field. If the integrity bits for a ROM word are corrupted while the 32-bit data is unchanged, the read should still return the original 32-bit data word and should expose the corrupted integrity bits on the bus rather than silently regenerating clean integrity bits.

## Actual Behavior
`rom_ctrl_rom_reg_top` takes responses from `tlul_adapter_sram` and replaces their data integrity field instead of preserving the integrity bits that were stored with the ROM word. As a result, a ROM word whose stored integrity bits are wrong can still be read back with the correct 32-bit data but with a clean-looking TL-UL response integrity field, hiding the mismatch.

## Affected Function
The affected functionality is the ROM Controller (`rom_ctrl`) TL-UL read path for the ROM memory window, specifically the handling of ROM-provided integrity bits on read responses.

## Trigger Condition
This occurs when the ROM is read through its TL-UL memory window after ROM initialization has completed and the stored ROM contents already include explicit integrity bits. The bug is easiest to observe when a ROM location's integrity bits are modified independently of its 32-bit data before the read.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
