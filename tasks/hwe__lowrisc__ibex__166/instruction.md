The Ibex decoder fails to classify some register-register ALU instruction encodings as illegal. In this core configuration, a 32-bit register-register ALU instruction with bit 28 set is not a supported instruction, but the decoder can still let it execute and the core then falls through to the next instruction instead of taking an illegal-instruction exception. The affected functionality is illegal-instruction detection in the decoder for register-register ALU operations. The trigger condition is any register-register ALU encoding with `instr[28] = 1`. The expected behavior is that the instruction is treated as illegal and the core raises an illegal-instruction trap before any subsequent instruction is executed.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
