## Description
The KMAC (Keccak Message Authentication Code) hardware IP does not sufficiently harden the software-visible output path for its `STATE` window. Because the same KMAC block is also used by the OpenTitan key manager, the `STATE` window must fail closed whenever no software-readable state is valid.

## Expected Behavior
The `STATE` window must expose the Keccak state only when a software-visible digest/state is valid. In particular, while KMAC is idle and no digest/state is available for software, reads from `STATE` must return all zeros.

## Actual Behavior
When the software-visible state is invalid, the `STATE` output path can still reflect a non-zero internal Keccak state instead of zero. This weakens the hardening of the KMAC output path and can make it a single point of failure for observing activity that should not be exposed through the software interface.

## Affected Function
The bug affects the KMAC IP's software-visible `STATE` window output gating.

## Trigger Condition
The issue is triggered when software accesses the `STATE` window while KMAC is in a non-readable condition, especially the idle state before any digest/state has become valid for software, and the internal state path still contains non-zero data.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
