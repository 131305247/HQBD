## Description
In the Cryptographically Secure Random Number Generator (CSRNG) IP, the command-stage `genbits` response interface does not preserve the status of the last generated word across a dequeue boundary. The affected interface is the CSRNG command stage output seen by software or application consumers: `genbits_valid` indicates whether a staged 128-bit word is available, `genbits_bus` carries that word, and `genbits_fips` carries the associated status bit.

## Expected Behavior
After a `genbits` word has been staged and then consumed, `genbits_valid` should deassert on the next cycle, but the interface should continue to present the last staged word and its associated `genbits_fips` status bit until a later word overwrites them. Whether the values are currently consumable must be determined only by `genbits_valid`; deasserting `genbits_valid` must not itself clear the held status bit.

## Actual Behavior
When the staged word is consumed and `genbits_valid` goes low, the command-stage logic drives `genbits_fips` low immediately instead of retaining the last staged status bit on the idle cycle after the dequeue.

## Trigger Condition
This occurs when CSRNG has queued a `genbits` word with `genbits_fips` asserted, the consumer accepts that word, and the interface transitions from `genbits_valid = 1` to `genbits_valid = 0` on the following cycle.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
