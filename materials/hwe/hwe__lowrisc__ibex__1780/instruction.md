The bug is in the CSR write path for Physical Memory Protection (PMP/ePMP). After the Machine Security Configuration CSR (`mseccfg`) enables Machine Mode Lockdown (`mseccfg.MML`) and Rule Locking Bypass (`mseccfg.RLB`) remains clear, a write to a PMP configuration CSR (`pmpcfg`) that would create a locked executable region for M-mode only is still accepted and changes the PMP entry. The expected behavior is that this write is ignored: the existing PMP entry must remain unchanged, and the CSR access must not raise an illegal-instruction error.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
