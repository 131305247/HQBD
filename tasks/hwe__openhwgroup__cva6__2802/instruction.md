## Description
CVA6's memory management unit (MMU) reports load/store misaligned exceptions on a one-cycle-delayed interface to the load/store unit (LSU). The LSU consumes the MMU response one cycle after the request phase, but the misaligned-exception state is not kept with the originating request across that delay. As a result, the exception seen with an LSU response can come from the wrong request cycle instead of the memory access that actually faulted.

## Expected Behavior
For RISC-V load and store address-misaligned faults, the exception reported by the MMU-to-LSU response path must belong to the same memory access that caused it. A response for a misaligned access should appear on the following LSU response cycle with the correct misaligned exception, and a cycle with no pending LSU response must not expose a leftover misaligned exception.

## Actual Behavior
The MMU can present a misaligned exception from the wrong cycle. This can misattribute the exception to a different load/store response, and in the boundary case where the original misaligned access is followed by a cycle with no LSU request, a stale misaligned exception can still remain visible.

## Affected Function
The MMU-to-LSU load/store response path for misaligned-access exception reporting.

## Trigger Condition
This occurs when a misaligned load or store enters the MMU and the corresponding LSU response is consumed one cycle later. If the next cycle does not match the original request context, especially when there is no new LSU request, the misaligned exception can be reported on the wrong cycle or leak into the idle cycle.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
