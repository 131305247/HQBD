The Ibex load-store unit mishandles a store whose address is not naturally aligned and therefore has to be split into two internal memory transactions. If the first transaction returns a memory fault, the unit can report the store as complete and raise the store fault immediately, even though the second half of the split access is still outstanding. The expected behavior is that the second transaction is still issued and allowed to finish, and the store fault is reported only after responses for both halves of the split access have been received.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
