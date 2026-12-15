## Description
CVA6 supports embedded or no-MMU configurations in which load/store accesses do not go through virtual-memory translation, but PMP (Physical Memory Protection) must still remain active on those accesses. After PMP is extracted from the MMU, the standalone data-access path can stop enforcing PMP or fail to forward the resulting exception.

## Expected Behavior
When MMU translation is disabled for a load/store access, CVA6 must still apply PMP checks to the physical address. If a PMP entry denies the access, the load/store unit must report a valid access-fault exception instead of allowing the access to complete. For a denied store, the exception cause must be `ST_ACCESS_FAULT`.

## Actual Behavior
In an embedded or no-MMU configuration, a store that should be blocked by PMP can complete without raising the required store access-fault exception.

## Affected Function
PMP integration for the load/store data path outside the MMU, including propagation of PMP-generated access-fault exceptions back to the load/store unit.

## Trigger Condition
The issue appears when CVA6 uses the non-MMU load/store path and software issues a store to an address covered by a PMP rule that denies the access, including the case of a locked PMP entry in machine mode.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
