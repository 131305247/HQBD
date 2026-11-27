The ICache prefetch pipeline (`IPrefetchPipe`) does not reset its stage-1 and stage-2 virtual-address registers to a defined value. After reset, those registers can hold X/unknown state, and that state can be consulted when the first prefetch request enters the pipeline. This can cause the first post-reset prefetch request to be cancelled spuriously, so the normal iTLB lookup and metadata-read request are not issued. The expected behavior is that reset leaves `IPrefetchPipe` in a defined idle state, and the first prefetch request after reset should proceed normally by issuing both the iTLB lookup and the metadata lookup instead of being dropped because of uninitialized address state.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
