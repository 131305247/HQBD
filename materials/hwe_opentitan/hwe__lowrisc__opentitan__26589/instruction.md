The Access Control Range Check (`ac_range_check`) IP filters TileLink Uncached Lightweight (TL-UL) requests against configured address ranges and permissions. If a request matches multiple enabled ranges, the lowest-index matching range has priority and is supposed to determine whether that specific access type is allowed.

The current RTL can violate that priority rule when overlapping enabled ranges disagree on permissions by access type. In particular, a higher-priority range that denies reads but allows writes can be overridden by a lower-priority overlapping range that allows reads but denies writes, causing a read request that hits both ranges to be forwarded even though the higher-priority range should block it.

Expected behavior is that `ac_range_check` resolves permissions per requested access type using the highest-priority matching range. In the overlapping-range scenario above, the read must be denied: the filtered TL-UL request must not be forwarded, the module must generate its deny response, and, when deny logging is enabled, `LOG_STATUS.deny_range_index` must report the index of the range that actually caused the deny. The same overlap must still allow the write request, because the highest-priority matching range permits writes.

Trigger condition: at least two enabled `ac_range_check` ranges overlap on the same address, the lower-index range has higher priority, and the overlapping ranges grant different access types for that address. The bug is visible when a request uses an access type that the highest-priority matching range denies but a lower-priority matching range allows.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
