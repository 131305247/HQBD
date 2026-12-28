Observed behavior: when hardware misaligned-store handling is enabled and a misaligned store is handed from StoreUnit to the MisalignBuffer, a TLB response that raises a store guest page fault can lose the guest physical address (gpaddr) for that store on the misaligned-store path. Expected behavior: the same path should report the store guest page fault together with the TLB-reported gpaddr, so the fault is associated with the correct guest physical address. Affected function: StoreUnit's handoff of misaligned stores to the MisalignBuffer in the memory pipeline, specifically guest page fault reporting. Trigger condition: a misaligned store takes the MisalignBuffer path and the TLB returns a store guest page fault with a valid gpaddr.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
