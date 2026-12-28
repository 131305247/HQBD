The verification team has identified the following functional and protocol failures in our UART RTL (`rvx_uart.v`):

1. **No transmit or receive operation**
   The transmit bit counter (`tx_bit_counter`) never increments, and the transmit register (`tx_register`) is never loaded or shifted. The UART transmit line (`uart_tx`) is stuck, floating, or produces invalid transitions. No serial data is emitted for any write sequence. The receive path is similarly inoperative: no activity is observed on receive signals, no data is captured into `rx_register` or `rx_data`, and no UART frames or interrupts are detected for incoming stimulus.

2. **Register map and protocol non-compliance**
   Register reads always return zero, garbage, or static values (`REG_RDATA`, `REG_READY`, `REG_RXSTATUS`). The `read_response` and `write_response` signals are inconsistently or incorrectly asserted. Register address decoding is unreliable—mapped registers are not accessed or updated as intended.

3. **State machine and reset handling failures**
   The FSMs controlling TX and RX logic do not respond to writes, reads, or UART transitions. No active state transitions or protocol progress is observed. Reset logic is ineffective for all key state elements (`tx_register`, `rx_register`, counters\`), and the module does not return to a valid idle state after reset.

4. **No timing or baud-rate activity**
   All baud-rate-related counters and clocks are idle or misaligned. The UART output and status signals do not toggle or exhibit valid framing at any point during simulation.

You’ll find:

* The RTL source in `code/hardware/rvx_uart.v`
* Revise the RTL implementation to produce a corrected, self-contained Verilog `rvx_uart.v` module that fully conforms to the specification in `rvx_uart_spec.md` and resolves the bugs.

Your task is to identify and fix the TX/RX logic, register map, FSM, and protocol bugs to restore functional UART operation and simulation compliance.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
