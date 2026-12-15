The verification team has discovered that our `rvx` top-level module—which integrates a RISC-V core (`rvx_core`), memory, peripherals (UART, timer, GPIO, SPI), and a centralized interconnect (`rvx_bus`)—is exhibiting **complete functional failure** during simulation. Although the processor issues memory and I/O requests, **none of the transactions complete**:

* **No read or write transactions are acknowledged.**
* **The processor appears stuck at reset or fetching from the wrong address.**
* **UART interrupts never trigger.**
* **The GPIO and SPI peripherals show no observable activity.**
* **The timer never generates an interrupt.**

You’ll find:

* The top-level RTL in `/code/hardware/rvx.v`
* Submodules located in the same directory, including:

  * `rvx_core.v`
  * `rvx_bus.v`
  * `rvx_ram.v`
  * `rvx_uart.v`
  * `rvx_mtimer.v`
  * `rvx_gpio.v`
  * `rvx_spi.v`

 ** task**: Identify and fix the root cause(s) of the deadlock or transaction failure in the `rvx` system. Focus on broken interconnect logic, stalled bus arbitration, invalid signal routing, unacknowledged handshakes, or peripheral-side failures in address decoding, data response, or interrupt propagation.

Please provide the specific bug fix .

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
