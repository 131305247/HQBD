## Description
The OpenTitan SPI Device IP, when operating in flash mode, lacks dedicated command-info Control and Status Registers (CSRs) for the standard SPI flash Write Enable (WREN, opcode 0x06) and Write Disable (WRDI, opcode 0x04) commands. These commands control the write enable latch (WEL) and are issued by an external SPI flash master before program or erase operations, so they are part of the flash command path that hardware must recognize without depending on firmware latency.

## Expected Behavior
The SPI Device flash command interface should expose dedicated software-visible command-info CSRs for WREN and WRDI. Software should be able to program and read back the opcode definitions for these two commands through the register interface, so WREN and WRDI are represented in the flash-mode command-info CSR map in the same way as the other special flash commands.

## Actual Behavior
In the affected implementation, the SPI Device register model has no dedicated command-info CSRs for WREN or WRDI. Software cannot program or read back per-command entries for these opcodes, leaving the flash-mode command-info interface incomplete for these two standard commands.

## Trigger Condition
The problem appears when the SPI Device IP is used in flash mode and software or verification expects dedicated register entries for WREN and WRDI, especially in flows where an external SPI flash master issues WREN or WRDI before a write, page-program, or erase operation.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
