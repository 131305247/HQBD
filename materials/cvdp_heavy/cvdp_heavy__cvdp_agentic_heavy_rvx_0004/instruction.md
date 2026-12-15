Implement a top-level module named `rvx` in `/code/hardware/rvx.v`. The module serves as a RISC-V-based SoC wrapper that instantiates and connects the following submodules using a centralized Wishbone-compatible interconnect. All submodules are implemented in individual `.v` files. Your task is to integrate them without modifying their internal functionality.

---

###  Top Module Overview

* Integrates a RISC-V CPU (`rvx_core.v`), RAM, and peripherals (UART, timer, GPIO, SPI).
* Uses `rvx_bus.v` to handle address decoding and routing of Wishbone transactions.
* Exposes external interfaces for UART, SPI, GPIO, and a timer interrupt.
* Operates synchronously using the provided system clock and reset signals.

---

###   Top-Level Ports (Interface of `rvx.v`)

* `clk`: Input. System clock for all synchronous logic.
* `rst`: Input. Active-high synchronous system reset.
* `uart_rx`: Input. Serial data input from the host (UART).
* `uart_tx`: Output. Serial data output to host (UART).
* `spi_sck`: Output. Serial clock for SPI communication.
* `spi_mosi`: Output. SPI data output to slave devices.
* `spi_miso`: Input. SPI data input from slave devices.
* `spi_cs`: Output \[4-bit]. Chip-select lines for up to 4 SPI slaves.
* `gpio_io`: Inout \[16-bit]. Bidirectional general-purpose I/O lines.
* `irq_timer`: Output. Interrupt line from the machine timer to the processor.

---

###   Submodule Interface Summaries

####   `rvx_core.v`

* Acts as the **Wishbone master**.
* Outputs control signals such as cycle/strobe/enable, byte select, address, and write data.
* Inputs read data and acknowledge from the bus.
* Drives all transactions initiated by the CPU to peripherals and memory.

####   `rvx_bus.v`

* Routes transactions from the core to specific peripheral slaves based on address decoding.
* Accepts a single set of Wishbone master inputs from `rvx_core.v`.
* Outputs separate Wishbone signals to each peripheral: RAM, UART, timer, GPIO, and SPI.
* Collects response signals from each peripheral and forwards them to the core.

####   `rvx_ram.v`

* Functions as a Wishbone slave module.
* Accepts Wishbone signals for read and write transactions (cycle, strobe, write enable, select, address, write data).
* Responds with read data and acknowledges.

####   `rvx_uart.v`

* A Wishbone slave that supports serial communication.
* Accepts Wishbone control and data signals.
* Connects to `uart_rx` (receive line from host) and `uart_tx` (transmit line to host).

####   `rvx_mtimer.v`

* Machine-mode timer with compare and time-base registers.
* Accepts standard Wishbone control signals.
* Outputs an interrupt signal (`irq_timer`) when timer conditions are met.

####  `rvx_gpio.v`

* General-purpose I/O controller.
* Wishbone slave with control and status registers.
* Interfaces directly with 16 bidirectional `gpio_io` signals.
* Supports configuration for input/output direction and pin state.
* Address range: `0x1000_0200 – 0x1000_02FF`.

####   `rvx_spi.v`

* SPI master controller with Wishbone interface.
* Sends and receives data over `spi_mosi` and `spi_miso`.
* Drives `spi_sck` and 4 chip-select lines (`spi_cs`).

---

###  **Module functionality** of `rvx.v`

1. **RISC-V SoC Integration**
   The `rvx` module integrates a 32-bit RISC-V processor core (`rvx_core.v`) with multiple peripherals using a shared Wishbone bus (`rvx_bus.v`), forming a compact and extensible SoC.

2. **Centralized Bus Communication**
   All memory and peripheral transactions initiated by the CPU are routed through the Wishbone bus interconnect, which performs address decoding and arbitration.

3. **Memory Access**
   Internal RAM (`rvx_ram.v`) is used for both instruction fetch and data storage, mapped to the low address range for fast access.

4. **Peripheral Mapping**
   Peripherals such as UART (`rvx_uart.v`), Timer (`rvx_mtimer.v`), GPIO (`rvx_gpio.v`), and SPI (`rvx_spi.v`) are memory-mapped and accessible via standard load/store instructions from the CPU.

5. **External Interfaces**
   The module exposes external interfaces for UART, SPI, GPIO, and a timer interrupt, enabling communication with the outside world and external devices.

6. **Interrupt Handling**
   The machine timer (`rvx_mtimer.v`) can trigger interrupts to the core via the `irq_timer` signal, supporting time-based events or scheduling.

7. **Programmable I/O**
   The GPIO module provides flexible digital input/output control over 16 bidirectional pins, allowing dynamic reconfiguration.

8. **SPI Communication**
   The SPI master supports communication with multiple SPI slave devices using up to 4 chip-select lines and standard full-duplex signaling.

9. **Serial Console Support**
   The UART module provides a serial interface for debugging, data exchange, or console communication with a host system.

10. **Clock and Reset Control**
    All modules operate synchronously with the system clock (`clk`) and reset (`rst`) inputs, ensuring deterministic behavior and proper initialization.

---

###   Integration Requirements

* Instantiate **all submodules** listed above in `rvx.v`.
* Connect the **Wishbone master interface** of `rvx_core.v` to the master port of `rvx_bus.v`.
* Connect each peripheral’s **Wishbone slave interface** to `rvx_bus.v`.
* Map the **external I/O ports** to their respective submodule connections (UART, SPI, GPIO, interrupt).
* Ensure system-wide synchronous behavior using `clk` and `rst`.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
