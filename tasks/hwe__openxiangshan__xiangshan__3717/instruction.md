`CSRPermitModule` decides whether a CSR access is legal. In XiangShan, accesses to the supervisor timer compare CSRs (`stimecmp` and `vstimecmp`) from any privilege level below machine mode should raise `EX_II` (illegal instruction) when timer access is blocked by `mcounteren.TM = 0` or `menvcfg.STCE = 0`. The bug is that this permission check can be skipped, so a lower-privilege access is treated as legal when it should fault. The verified failing case is a non-M-mode read of `vstimecmp` with `mcounteren.TM` cleared: it must raise `EX_II`, while the same access from M-mode must remain legal.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
