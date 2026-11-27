The Ibex RISC-V Formal Interface (RVFI) used by the execution tracer is not aligned with instruction retirement. In the current behavior, `rvfi_valid` can become true only after a later program-counter change, so the RVFI record for a retired instruction is emitted one cycle late and may be paired with the PC and instruction data of a different instruction. This affects the RVFI/tracer path that records retired instructions.

Expected behavior is that every retired instruction becomes visible to RVFI immediately when it retires, without waiting for a later PC update, and that each RVFI record corresponds to exactly one retired instruction in retirement order. The instruction value in that record, the PC of the retired instruction, and the next PC or branch target must all describe the same instruction. This must also work for 16-bit RISC-V compressed instructions, including consecutive compressed instructions: they should appear as separate retire records with 2-byte PC advances and a usable instruction value for tracing, rather than being delayed, merged into a later record, or shown as invalid.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
