The `dret` handling logic in `DretEventModule` restores the privilege state incorrectly when leaving debug mode. If the saved return privilege in `dcsr.PRV` is Machine mode and the saved virtualization bit in `dcsr.V` is set, the module can restore a state equivalent to `PRV=M` with virtualization still enabled. The expected behavior is specific: a `dret` that returns to Machine mode must clear virtualization (`V=0`), while a `dret` that returns to a lower privilege mode should still restore the saved virtualization bit. The bug is triggered on a debug return to Machine mode with `dcsr.V=1`.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
