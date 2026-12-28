## Description
In the SPI Device upload path, command and address entries are stored in a shared dual-port SRAM and later exposed to software through the command FIFO (CmdFifo) and address FIFO (AddrFifo) in the system clock domain. The affected logic is the `spid_upload` path that issues the system-side SRAM accesses for those two FIFOs after an upload-enabled SPI flash transaction captures an opcode and address.

## Expected Behavior
If the shared SRAM arbiter delays the system-side CmdFifo or AddrFifo request, the pending entry must be held until the grant arrives. After the grant and SRAM response complete, software must still be able to read the uploaded command byte and captured address from the corresponding FIFO outputs in the same order they were recorded.

## Actual Behavior
The upload path can treat a system-side CmdFifo or AddrFifo SRAM request as accepted before the arbiter actually grants it. When the grant is delayed, the read side can advance too early, causing the uploaded command or address entry to disappear or never become visible to software. Software can then miss the upload record or wait indefinitely for FIFO data that should be present.

## Trigger Condition
The bug is triggered during an upload-enabled SPI flash transaction that records both a command byte and an address, when the system-clock-domain SRAM request for CmdFifo or AddrFifo is not granted immediately and remains stalled for one or more system clock cycles.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
