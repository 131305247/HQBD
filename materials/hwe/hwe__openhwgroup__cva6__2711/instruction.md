## Description
In the CV32A65X configuration of CVA6, the RISC-V machine interrupt CSRs expose the machine software interrupt bits even though the specification says these bits are not implemented for this single-hart system. Specifically, bit 3 of `mip` (`MSIP`, machine software interrupt pending) and bit 3 of `mie` (`MSIE`, machine software interrupt enable) should be fixed to zero.

## Expected Behavior
For CV32A65X, reads of `mip.MSIP` and `mie.MSIE` must always return `0`. Writing `mie` with `MSIE=1` must not make that bit read back as `1`, and `mip.MSIP` must remain `0` rather than becoming visible as pending state.

## Actual Behavior
The RTL allows the machine software interrupt bits to become visible instead of remaining hardwired to zero. As a result, software can observe `mie.MSIE=1` after writing `mie`, and `mip.MSIP` can appear set in a configuration where both bits should be read-only zero.

## Affected Function
This affects the CSR logic that implements the RISC-V machine interrupt enable and pending registers (`mie` and `mip`) for the CV32A65X configuration.

## Trigger Condition
The bug appears when software reads or writes the machine software interrupt bits in CV32A65X, especially when writing `mie` with bit 3 set or when observing the pending software-interrupt state in `mip`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
