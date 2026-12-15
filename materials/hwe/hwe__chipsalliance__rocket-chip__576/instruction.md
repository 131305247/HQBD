In `HastiXbar`, which arbitrates Hasti bus requests from multiple masters to slaves, the `hready` response can be propagated to a master that was not granted the single available slave. When two or more masters contend for one slave and that slave is ready, an ungranted master may also see `hready` asserted and advance as if its request had been accepted. The expected behavior is that in an N-masters-to-1-slave configuration, only the currently granted master should observe the slave's `hready` signal, and any other contending master must remain stalled until it is granted access.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
