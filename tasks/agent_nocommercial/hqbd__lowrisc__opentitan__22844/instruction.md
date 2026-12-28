## Description
In the AES IP's masked key expansion path, a `SubWord` operation implemented with Domain-Oriented Masking (DOM) S-Boxes takes multiple cycles. The masking pseudo-random number generator (PRNG) provides pseudo-random data (PRD) to those S-Boxes, and each `SubWord` operation is expected to use one stable PRD sample for its full duration.

## Affected Function
The affected logic is the AES key expansion module's masked `SubWord` datapath, specifically the PRD feeding path for the DOM S-Boxes used during round-key generation.

## Expected Behavior
When AES masking is enabled and the DOM S-Box implementation is selected, the PRD associated with one key-expansion `SubWord` operation must be sampled once for that operation and then remain unchanged until that same `SubWord` operation completes. Changes in the upstream masking PRNG output before the next `SubWord` load must not change the PRD bits already being used by the in-flight operation.

## Actual Behavior
The key expansion path can still expose live masking-PRNG output to an in-flight DOM `SubWord` operation instead of a buffered per-operation sample. If the masking PRNG output changes after `SubWord` has started, the PRD bits seen by the S-Boxes can change in the middle of that multi-cycle operation.

## Trigger Condition
This occurs in the AES key expansion path when masking is enabled, the DOM S-Box implementation is used, a `SubWord` operation has already started, and the masking PRNG output changes in later cycles before that `SubWord` operation completes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
