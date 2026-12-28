## Description
The KMAC (Keccak Message Authentication Code) accelerator exposes a software-readable `STATE` window containing the terminal 1600-bit Keccak state for software-driven operations. When the operation uses a sideloaded secret key from the Key Manager, this visibility is too broad: software can read the Keccak capacity portion of the state, even though only the output-bearing rate portion should be visible.

## Expected Behavior
For a KMAC operation that uses a sideloaded Key Manager key, once the terminal Keccak state becomes readable through the `STATE` window, software should still be able to read the rate portion used to obtain the digest, but it must not be able to read the capacity portion. The capacity is the last `2 * security_strength` bits of the 1600-bit Keccak state. For operations that do not use a sideloaded key, the software-visible state should remain unchanged.

## Actual Behavior
When a sideloaded-key KMAC operation reaches the software-visible state/output phase, reading the `STATE` window returns the full terminal Keccak state, including the capacity bits. Exposing the full state breaks the assumption that an attacker sees only the KMAC output; with a known message, the extra state visibility can allow software to work backward through the Keccak permutation and recover information about the sideloaded secret key.

## Affected Functionality
This affects the KMAC accelerator's software-visible state path for software-driven operations that use a Key Manager sideloaded key.

## Trigger Condition
This issue is triggered when software starts a KMAC operation with a sideloaded secret key from the Key Manager, the operation reaches the phase where the terminal Keccak state is exposed through the `STATE` window, and software reads that state. In that situation, the capacity portion becomes visible even though it should remain hidden.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
