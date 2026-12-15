## Description
The `entropy_src` IP has a BOOT mode that uses light health-test thresholds stored in OTP (One-Time Programmable) memory so ROM can obtain entropy before later firmware initialization. It also has a post-boot path that is intended to produce Federal Information Processing Standards (FIPS)-qualified entropy only after firmware has programmed stricter health-test thresholds. The bug is in the `entropy_src` main finite state machine (FSM): when the block is left enabled after BOOT mode, it automatically leaves the BOOT path and enters the post-boot startup/FIPS path while those stricter thresholds are still at their default relaxed values.

## Expected Behavior
If `entropy_src` is enabled during ROM boot with only the BOOT thresholds configured, it may produce BOOT-mode entropy only. After the BOOT phase finishes, the main FSM must not automatically enter the post-boot startup/FIPS path. No seed generated before firmware has populated the stricter post-boot health-test thresholds may be exposed or labeled as full-entropy / FIPS-qualified output.

## Actual Behavior
The main FSM automatically transitions from BOOT mode into the post-boot startup/FIPS path without waiting for the stricter post-boot thresholds to be programmed. As a result, seeds generated after the BOOT phase can be treated as full-entropy / FIPS-qualified output even though the intended stronger health checks are not yet in place.

## Affected Function
The affected logic is the `entropy_src` IP's main FSM, specifically the BOOT-mode to post-boot startup/FIPS handoff.

## Trigger Condition
This occurs when ROM enables `entropy_src` using BOOT thresholds from OTP, leaves the stricter post-boot thresholds at their default relaxed values for later firmware configuration, and the block remains enabled when the BOOT phase completes.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
