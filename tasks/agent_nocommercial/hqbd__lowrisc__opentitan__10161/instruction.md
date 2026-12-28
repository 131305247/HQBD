## Description
In the Earl Grey top-level `xbar_main` TileLink Uncached Lightweight (TL-UL) interconnect, the RISC-V Debug Module (RV_DM) System Bus Access (SBA) path exposed over JTAG is expected to reach the control and status registers (CSRs) of both SPI Host controller instances, `spi_host0` and `spi_host1`. The affected functionality is the debug-access routing from `rv_dm.sba` to those two SPI Host IP blocks.

## Expected Behavior
A debugger-issued RV_DM SBA read to the `spi_host0` or `spi_host1` CSR address window should be accepted by the main crossbar, routed to the selected SPI Host instance, and return a normal TL-UL read response from that instance without an access error.

## Actual Behavior
`spi_host0` and `spi_host1` are not reachable through the RV_DM SBA path. A JTAG-initiated SBA read to either SPI Host CSR window is not forwarded to the selected SPI Host instance, so the read does not complete as a normal SPI Host CSR access.

## Trigger Condition
The bug is triggered when the debugger uses RV_DM SBA over JTAG to access either SPI Host CSR address window, for example by performing a basic CSR read of `spi_host0` or `spi_host1`. Other RV_DM SBA targets are not the failing case described here.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
