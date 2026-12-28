## Description
The affected functionality is the Key Manager DPE (DICE Protection Environment) advance path that prepares input data for KMAC (Keccak Message Authentication Code) when software derives a new DICE (Device Identifier Composition Engine) context from a source slot. A slot becomes invalid after a successful erase operation. If software later issues another advance using that erased slot as the source, the operation is reported as a failure, but the data sent on the `kmac_data_req` bus is still treated as valid advance message material.

## Expected Behavior
An advance request whose source slot has been erased must not present valid derivation data to KMAC. The advance should fail, and any KMAC input associated with that failed advance must be marked invalid so randomized data is used instead of real advance message material from the erased slot.

## Actual Behavior
After a slot is populated and then erased, a subsequent advance that reuses that slot as the source fails at the operation-status level, but the KMAC-side request still carries data marked as valid. As a result, an invalid advance on an erased slot can drive non-randomized advance message material on the KMAC input path.

## Trigger Condition
A Key Manager DPE slot is first populated by a successful advance operation, then erased, and then used again as the source of another advance request while the block is otherwise operational.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
