## Description
The KMAC (Keccak Message Authentication Code) IP exposes an entropy refresh threshold that controls after how many hash operations the block should request a new entropy seed from the EDN (Entropy Distribution Network). This threshold is configuration state and is intended to be protected by shadowed control and status register (CSR) semantics.

## Expected Behavior
The KMAC entropy refresh threshold CSR must behave as a shadowed register. After the first write of an update sequence, software should still read back the previously committed threshold value. The new threshold should become visible only after a second matching write completes the shadowed update.

## Actual Behavior
In the affected implementation, the entropy refresh threshold behaves like a normal writable CSR field instead of a shadowed one. After a single write, software can immediately read back the new threshold value even though the confirming second write has not occurred.

## Affected Function
This affects the KMAC CSR block's entropy refresh threshold configuration register, which controls the threshold used for requesting fresh entropy from the EDN.

## Trigger Condition
The bug appears when firmware updates the entropy refresh threshold while configuration writes are enabled but stops after the first write of the shadowed-register sequence. A read performed after that first write returns the new value instead of the previously committed threshold.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
