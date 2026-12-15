Modify the SystemVerilog testbench `rvx_spi_tb.sv` located in `/code/verif/` to add checker functionality for the `rvx_spi` module. The existing testbench already includes stimulus generators for CPOL/CPHA combinations, chip select switching, clock divider sweeps, RX sampling, and WDATA transfers. Enhance it by embedding **checker logic** to verify SPI behaviour against the expected outcomes. Each test case must be followed by a conditional check using `if-else` blocks with `$error` for failures and `$display` for passes.

The testbench must validate the following bugs with correct labelling:

**1. BUG\_1: Chip Select line assertion**

* Functionality: After writing a chip select value, the corresponding `cs[i]` output should be `0`.
* Check: If `cs[i] !== 0`, report failure.

**2. BUG\_2: RX\_REG POCI sampling**

* Functionality: When `poci = 1` and the SPI transaction begins, the RX register must capture this bit.
* Check: After clocking, `rx_reg[0] == 1`; else, error.

**3. BUG\_3: BUSY flag stuck at 0**

* Functionality: After SPI start, `read_data` at address `0x18` (BUSY) must be non-zero.
* Check: If BUSY stays `0`, log failure.

Also include:

* A summary report at the end using `$display`
* File to remain in `/code/verif` as `rvx_spi_tb.sv`

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
