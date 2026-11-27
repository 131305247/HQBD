Observed behavior: when Rocket Chip exports its debug module on an APB interface, some APB addresses that are not defined by the debug module are still decoded onto a real debug target. In particular, word-aligned addresses in the undefined gap between the end of the DMI-backed debug register range and the separate APB debug register block alias to valid debug registers. Expected behavior: undefined addresses on the APB debug interface must remain unmapped and must not decode to any valid debug register target. Affected function: APB address decoding and routing for the exported debug module interface. Trigger condition: enable the APB debug interface and access an undefined word-aligned address in that gap.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
