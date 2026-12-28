The OpenTitan Key Manager IP contains a hardware-input validation block that checks several hardware-supplied values before they are accepted. One of those values is the health-state input, which is 128 bits wide. In the current implementation, supplying an all-ones health-state value is incorrectly accepted because the check is performed using a wider 256-bit comparison width, so the narrower value is effectively treated as zero-extended during the invalid-value check.

Expected behavior: the health-state input must be validated at its native 128-bit width. When the health-state input is all ones at that width, it must be rejected as invalid, and the corresponding health-state valid indication must deassert.

Affected module: the Key Manager IP's hardware input validation logic, specifically the `keymgr_input_checks` path that validates the health-state input.

Trigger condition: this occurs when the Key Manager validates `health_state_i` and that input is driven to an all-ones 128-bit value while the other hardware inputs are otherwise valid.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
