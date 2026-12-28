## Description
The bug affects the OpenTitan SPI Host IP's `TXDATA` transmit window on the TileLink Uncached Lightweight (TL-UL) bus and the `ERROR_STATUS` register bits that can change as a side effect of bad transmit-window accesses. `TXDATA` is a memory-like FIFO window with byte-write support, not a conventional word-aligned control and status register (CSR).

## Expected Behavior
Writes to `TXDATA` that enable one or more byte lanes must be accepted using window semantics, even when the TL-UL address uses nonzero low bits to select a specific byte lane. These accesses must not return an alignment or access error merely because they are not word-aligned like a normal CSR write. Separately, `ERROR_STATUS` bits that are raised by invalid transmit-window accesses or TX FIFO overflow are hardware-updated status, so CSR verification must not assume they remain equal to the last software-predicted value after such traffic.

## Actual Behavior
The SPI Host transmit window is handled like a normal CSR path. As a result, byte-enabled or sub-word writes to `TXDATA` can be rejected with a TL-UL access or alignment error when the address low bits are nonzero, even though the target is a byte-write FIFO window. In the same stress scenario, side effects from erroneous `TXDATA` writes can change `ERROR_STATUS`, which then causes false mismatches if those status bits are treated as ordinary software-controlled CSR contents.

## Trigger Condition
The failure appears during randomized concurrent CSR and memory traffic to the SPI Host, especially when partial writes reach the `TXDATA` window at nonzero byte-lane offsets and resets are injected while traffic is in flight.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
