## Description
The OpenTitan Key Manager IP uses an internal pseudo-random number generator (PRNG) implemented as a linear feedback shift register (LFSR). That PRNG is periodically reseeded from EDN0, the Entropy Distribution Network endpoint connected to Key Manager. In the affected design, the reseed interval counter advances on Key Manager clock cycles after the block has started instead of advancing only when the internal PRNG state is updated. Because of this, the module can request fresh entropy from EDN0 even while it is idle and no PRNG updates are occurring.

## Expected Behavior
`RESEED_INTERVAL_SHADOWED` must define the number of internal PRNG updates between reseed requests. After a reseed completes, the counter must advance only when Key Manager activity updates the internal PRNG state. If the programmed interval has not been reached by PRNG updates, an idle Key Manager must not issue another EDN0 request merely because more clock cycles elapsed.

## Actual Behavior
After Key Manager is enabled and at least one operation advances the internal PRNG, the reseed interval counter keeps progressing with clock cycles even when the block is idle. Once enough idle cycles pass, Key Manager issues another EDN0 reseed request even though no additional PRNG updates have happened.

## Affected Function
The bug is in the Key Manager IP's PRNG reseed control, specifically the logic that interprets `RESEED_INTERVAL_SHADOWED` and decides when to request a new seed from the Entropy Distribution Network.

## Trigger Conditions
Program a small value in `RESEED_INTERVAL_SHADOWED`, enable Key Manager, and run an operation that updates the internal PRNG state. After that operation and any in-flight reseed complete, leave Key Manager idle. In the buggy design, another EDN0 reseed request appears after enough clock cycles, even though the idle period contains no PRNG updates.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
