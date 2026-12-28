## Description
In the OpenTitan flash controller IP (`flash_ctrl`), the host interface direct-read path for the flash data partition can decode memory-protection region attributes differently from controller-initiated flash accesses. The original issue reports that the host region decode does not incorporate the region enable (`EN`) bit, so a host direct read can use attributes from a region that is not actually enabled.

## Expected Behavior
For any flash data-partition address, the host interface direct-read path and the controller path must use the same effective access attributes. If an address falls inside the range of a memory-protection region whose `EN` bit is not active, that region must not affect the access; the host direct read must behave as if the disabled region were absent, matching the controller's view of the same address. In particular, in a configuration where scrambling is enabled for the effective access, a word programmed and then read back through the controller must match the data returned by a host direct read of that same word.

## Actual Behavior
A host direct read can apply attributes from a memory-protection region based only on the address range, even when that region is disabled. As a result, the data returned by a host direct read can differ from the data returned by a controller read of the same programmed flash word.

## Trigger Condition
This occurs when a host interface direct read targets a flash data-partition address that lies within the range of a configured memory-protection region whose `EN` bit is not active. The regression exposes the bug when that location is then compared between the controller read path and the host direct-read path in a scramble-enabled configuration.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
