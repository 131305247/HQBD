`fetch_enable_i` is the input that allows the Ibex core to fetch instructions. When the core comes out of reset with `fetch_enable_i` low, the gated core clock can still toggle during the startup idle window instead of staying off. If `fetch_enable_i` is later asserted for only a single cycle, that start request can be missed. The affected reset/startup path is the logic that keeps the core quiescent until fetch is enabled. Correct behavior is that no gated core clock activity should occur while `fetch_enable_i` is low after reset, and even a one-cycle assertion of `fetch_enable_i` must be enough for the core to wake up and issue an instruction fetch request.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
