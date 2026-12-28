## Description
The SPI Device IP's flash-mode 4-byte address-configuration logic can lose a newly applied address-mode command when two SPI transactions are separated by little or no chip-select-bar (CSB) inactive time. In this context, EN4B enters 4-byte address mode and EX4B exits 4-byte address mode. The failure occurs in the path that keeps the flash-mode 4-byte address setting aligned between the SPI-clock-domain state and the software-visible configuration bit.

## Expected Behavior
After the SPI Device accepts EN4B, 4-byte address mode must remain enabled until a later EX4B command changes it. After the SPI Device accepts EX4B, 4-byte address mode must remain disabled until a later EN4B command changes it. A follow-up SPI transaction that is not another address-mode command, including a back-to-back status read, must not restore the previous address-width setting. Once synchronization completes, the software-readable `cfg.addr_4b_en` bit must report the same stable mode.

## Actual Behavior
If EN4B or EX4B is followed too quickly by another SPI transaction, the next CSB assertion can reapply an older mirrored value before the new state has fully propagated. This makes the 4-byte address setting transient. For example, EX4B can clear 4-byte mode briefly and then the mode becomes enabled again on the following transaction even though no new EN4B command was received.

## Trigger Condition
The bug is triggered in SPI Device flash mode when EN4B or EX4B is immediately followed by another SPI transaction with very short or zero CSB inactive time. A concrete manifestation is an EN4B or EX4B command followed right away by a status-read transaction; repeated alternation between EN4B and EX4B under this short-idle condition exposes the stale-state overwrite.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
