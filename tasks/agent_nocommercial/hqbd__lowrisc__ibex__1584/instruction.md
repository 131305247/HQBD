When memory-data integrity checking is enabled through MemECC, Ibex currently handles a load response with bad integrity/ECC bits through the normal synchronous exception path. Instead, a load-data integrity failure must be treated as an internal interrupt that enters the Non-Maskable Interrupt (NMI) vector rather than the standard exception vector. The affected behavior spans the load/store unit's handling of load-data integrity failures and the controller logic that selects between exception and interrupt entry. The bug is triggered when a load completes and the returned data fails the integrity check.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
