In XiangShan, the load/store unit (LSU) generates a fast wakeup signal to let dependent instructions proceed early when a load hits in the data cache (DCache). The bug is that this fast wakeup decision can follow an earlier cache hit indication instead of the LSU-visible DCache hit result for the same load. Under the trigger condition where a load sees an early hit-way or tag-match indication but the later DCache result is actually a miss, the LSU may still assert fast wakeup. The affected function is the LoadUnit fast-wakeup generation for DCache loads. The expected behavior is specific: fast wakeup must only be asserted for a confirmed DCache hit, and it must remain low whenever the DCache result is a miss.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
