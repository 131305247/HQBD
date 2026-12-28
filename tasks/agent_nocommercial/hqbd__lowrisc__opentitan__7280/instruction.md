## Description
The KMAC (Keccak Message Authentication Code) IP's `kmac_entropy` submodule does not keep the selected entropy source stable after software finishes configuration. Once software asserts `entropy_ready` and the block has already completed an initial entropy-seeding cycle, a later write to the `CFG.entropy_mode` register can still affect the live entropy path even though the IP has not been reset.

## Expected Behavior
After `entropy_ready` is asserted, the entropy mode for the current KMAC session must remain fixed until the KMAC IP is reset and configured again. A software write to `CFG.entropy_mode` after that point must not change how a later entropy refresh is handled. For example, if the session was configured to use EDN (Entropy Distribution Network) entropy, a subsequent refresh in the same session should still request and consume EDN-provided seed data, even if software writes `EntropyModeNone` before the refresh.

## Actual Behavior
After a previous operation has completed and the entropy block is back in its ready state, `kmac_entropy` still observes the live `CFG.entropy_mode` value. If software changes the mode from `EntropyModeEdn` to `EntropyModeNone` without resetting the IP, the next refresh can behave as though the mode changed mid-session instead of preserving the original EDN-backed configuration.

## Affected Function
This affects the KMAC `kmac_entropy` entropy refresh and reseed path that supplies entropy to the SHA3/KMAC datapath.

## Trigger Condition
Configure `kmac_entropy` to use EDN entropy, assert `entropy_ready`, let it complete an initial seed or hash-related entropy cycle, and then, without resetting the KMAC IP, rewrite `CFG.entropy_mode` to `EntropyModeNone` before requesting another entropy refresh.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
