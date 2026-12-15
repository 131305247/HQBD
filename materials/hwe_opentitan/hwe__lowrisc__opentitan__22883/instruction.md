## Description
In the CSRNG (Cryptographically Secure Random Number Generator) CTR_DRBG (counter-mode deterministic random bit generator) command-preparation path, the per-instance reseed counter is initialized incorrectly for a newly instantiated instance.

## Affected Function
The affected functionality is the CSRNG CTR_DRBG command-preparation logic that prepares the key, value, and reseed-counter state for an instance immediately after an Instantiate command completes.

## Expected Behavior
The per-instance reseed counter must equal the number of completed Generate requests since the instance was last seeded with fresh entropy. Immediately after a successful Instantiate command, before any Generate request has completed, the reseed counter must be 0. The counter must increase only when Generate requests complete.

## Actual Behavior
After a successful Instantiate command, the prepared CSRNG state reports a reseed counter of 1 even though no Generate request has completed yet. A freshly instantiated instance therefore appears one Generate request older than it actually is.

## Trigger Condition
The bug is triggered when a CSRNG instance is instantiated and the resulting state is observed immediately after the command is acknowledged, before any Generate request completes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
