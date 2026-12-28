## Description
OpenTitan's Key Manager (keymgr) uses decoy masked values on the `keymgr_kmac_if` interface whenever no real advance, identity-generation, or output-generation result is being returned. That interface feeds both the KMAC (Keccak Message Authentication Code) data path and the masked sideload key path used by downstream hardware. In the affected implementation, the idle decoy values are not diversified correctly across the two masked shares and the KMAC decoy input.

## Expected Behavior
When `keymgr_kmac_if` is idle, including immediately after reset before the first operation, the sideload value must preserve two distinct masked shares: the first output share must reflect the first entropy share and the second output share must reflect the second entropy share, so the idle sideload value does not collapse into two identical shares. In the same idle state, the decoy word sent to KMAC must be derived from a permuted version of the second entropy share, so the dummy KMAC input is also diversified instead of being a predictable raw copy.

## Actual Behavior
In the buggy idle path, the sideload output duplicates the first entropy share into both masked shares, while the KMAC decoy input reuses the second entropy share without the extra permutation. As a result, the placeholder values seen on the sideload path and KMAC path are more predictable than intended, and the masked sideload value collapses to an effective zero value.

## Affected Function
This affects the OpenTitan Key Manager `keymgr_kmac_if` submodule, specifically its decoy-data generation for the KMAC data interface and the masked sideload key path.

## Trigger Condition
The issue is triggered whenever `keymgr_kmac_if` is idle and driving decoy data rather than a real result, including the post-reset idle state and any cycle in which no advance, identity-generation, or output-generation transaction is active.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
