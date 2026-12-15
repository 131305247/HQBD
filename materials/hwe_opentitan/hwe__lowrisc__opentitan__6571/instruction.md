OpenTitan's SPI Device IP has a bug in its flash-emulation mode command parser (`FlashMode`). In this IP, some software-configurable `cmd_info` control/status register (CSR) entries are reserved for internal flash-mode commands, including read commands. The parser is expected to decide which internal datapath to activate from the opcode stored in the relevant `cmd_info` entry, but for the flash read-command path it still behaves as if only the legacy fixed opcode values are valid.

Expected behavior: when the SPI Device IP is in `FlashMode` and software programs a non-default opcode into a flash-mode read-command `cmd_info` entry, the first received command byte matching that programmed opcode must select the internal read-command datapath. Matching only the old built-in opcode is not sufficient.

Observed behavior: after software changes a flash-mode read-command opcode in `cmd_info`, the parser does not recognize that new opcode on the first command byte and does not route the transaction to the internal read-command handling path unless the byte still matches the legacy hardcoded opcode.

Trigger condition: the SPI Device IP is operating in `FlashMode`, software has changed the opcode in a flash-mode read-command `cmd_info` CSR entry from its default value, and a transaction begins with that newly programmed opcode.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
