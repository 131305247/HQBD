`ICacheWayLookup` is the frontend ICache buffer that holds waylookup results until the main pipeline consumes them. The bug is that after this buffer accepts a waylookup write carrying an ITLB fetch exception, for example an access fault, it can still accept another write before the frontend is flushed. At that point the current fetch path should already be treated as invalid. The expected behavior is specific: once an exceptional waylookup entry has been accepted, `ICacheWayLookup` must block any further waylookup writes until a flush clears that exceptional state. The trigger condition is an exceptional waylookup write followed by another write attempt before that flush arrives.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
