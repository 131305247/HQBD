After the MemBlock IO optimization, XiangShan no longer compiles. In LoadQueueReplay, the memory-subsystem unit that decides which stalled load request should be replayed, the replay-selection logic contains invalid boolean expressions and references an undefined selection signal, so a normal XiangShan build fails during compilation. The expected behavior is that the MemBlock IO refactor leaves LoadQueueReplay's replay-selection logic well-typed and fully defined, and that a standard XiangShan configuration compiles successfully. The affected function is the load replay selection and arbitration logic in LoadQueueReplay. The issue is triggered when compiling the refactored MemBlock and load-replay path in a normal XiangShan build.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
