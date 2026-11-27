In Rocket's CSRFile, the control/status register block's `decode` interface is used to report whether a decoded instruction is illegal. When a core is configured for superscalar decode with `decodeWidth` greater than 1, `CSRFile.decode` still exposes only a single decode port. As a result, the decode stage cannot obtain separate illegal-instruction results for each instruction being decoded in parallel. The expected behavior is for `CSRFile.decode` to provide one decode port per decode slot, matching `decodeWidth`, so superscalar configurations can check each decoded instruction independently.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
