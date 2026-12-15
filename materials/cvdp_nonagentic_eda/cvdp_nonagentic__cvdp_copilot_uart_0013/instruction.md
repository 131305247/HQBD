
Can you generate SystemVerilog assertions to validate the behavior and specifications of the `UART`  . The module details and design requirements for assertion development are outlined below.

---

## **Specifications**

### **Interface:**  

**Parameter:**

- `DATA_WIDTH` : Determines the bit width of transmitted and received data. Default is 8.
- `BAUD_RATE` : Specifies the baud rate for communication. Default is 4800.
- `CLK_FREQ` : Clock frequency used for UART operations. Default: 50 MHz.

**Inputs:**

- `clk`: 50 MHz system clock. The positive edge of the `clk` controls the design.
- `reset`: Active HIGH Asynchronous reset signal.
- `tx_start`: Signal to start data transmission.
- `tx_data([DATA_WIDTH-1:0])`: Data to be transmitted.
- `rx`: Received serial data.

**Outputs:**

- `tx`: Transmitted serial data.
- `tx_ready`: Indicates when the transmitter is ready to accept new data.
- `rx_data([DATA_WIDTH-1:0])`: Received data output.
- `rx_ready`: Reception complete flag.
- `rx_bit_count([3:0])`: Monitor bit counting in reception.

## **Behavioral Requirements** 

- **`Transmission`:** If `tx_start` is HIGH then Load `tx_data` into shift register with the formatted frame `start bit`, `tx_data`, `parity` and `stop` bits. Shift out LSB-first at baud rate. TX(`tx`) completes when all bits are sent, setting `tx_ready` is HIGH.
- **`Reception`:** If `rx` is LOW detected then  Start reception, shift bits into `rx_shift_reg` at baud rate. After receiving `DATA_WIDTH` bits, check parity and stop bit. If valid, `rx_ready` should be HIGH and `rx_data` updates.
- **`Baud Timing`:**  If `tx_div_counter` and `rx_div_counter` regulate transmission and sampling. `rx_bit_count` tracks received bits.

---

## **Assertion Requirements** 

**1. Reset Behavior Verification**
 - Ensures that upon reset `(reset = 1)`:
 - `tx` is set to 1 (idle).
 - `tx_ready = 1` (transmitter ready).
 - `tx_busy = 0`, `rx_ready = 0`, `rx_busy = 0` (UART idle state).

**2. TX Ready & Busy Check**
- When `tx_ready` is asserted, the transmitter must not be engaged in an ongoing transmission when `tx_busy` has LOW.

**3. RX Start Bit Detection**
- The UART receiver `rx_busy` should be enabled when a falling edge is detected on `rx` (i.e., rx is LOW while rx_busy is also LOW) and If this condition is met, `rx_busy` must be set HIGH in the next clock cycle for the start of data reception.

**4. RX Data Integrity Check and RX Parity Validation**
- Ensures that when `rx_ready` is HIGH, `rx_data` correctly shifted into `rx_shift_reg` confirming proper data reception on the receiver side. Also, verifies that the computed parity of `rx_shift_reg` matches the received parity bit, ensuring error detection.

 **5. RX Baud Rate Timing Check**
- Ensures `rx_div_counter` resets correctly at zero and does not exceed BAUD_DIV - 1, maintaining correct bit sampling.

**6. RX Bit Counting Check**
- Ensures `rx_bit_count_internal` holds its previous value unless a new bit is received during RX operation.

---

Can you add SystemVerilog assertions to this RTL design to validate all specified behaviors? Please ensure assertions provide clear error messages for simulation failures and follow industry standards for concise, effective verification.



## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
