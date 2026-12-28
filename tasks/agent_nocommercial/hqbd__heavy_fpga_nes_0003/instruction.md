I've a `uart` module located at the following path:

```
/code/hw/src/cmn/uart/uart.v
```

In this `uart.v` module, the `uart_tx.v` submodule is already **instantiated** but **not yet implemented**. I need you to **implement the RTL module `uart_tx.v`** as per the following  description.

---

## Module Name

```verilog
uart_tx
```

---

## Description

The `uart_tx` module is a **UART transmitter** block responsible for serially transmitting 8-bit data over a single `tx` line using a **configurable baud rate**, **parity**, and **stop bits**.

It follows a **finite state machine (FSM)** approach with the following key stages:

- **Idle**
- **Start Bit**
- **Data Bits**
- **Optional Parity Bit**
- **Stop Bit(s)**

---

## Parameter Configuration

| Parameter                   | Description                                            | Default |
|----------------------------|---------------------------------------------------------|---------|
| `DATA_BITS`                | Number of bits in the input data                        | `8`     |
| `STOP_BITS`                | Number of stop bits to be sent at the end               | `1`     |
| `PARITY_MODE`              | Parity type: `0=NONE`, `1=ODD`, `2=EVEN`                | `1`     |
| `BAUD_CLK_OVERSAMPLE_RATE` | Oversampling factor (typically 16x baud clock)          | `16`    |

---

## Port List

### Inputs

| Signal          | Width        | Description                                      |
|-----------------|--------------|--------------------------------------------------|
| `clk`           | 1-bit        | System clock                                     |
| `reset`         | 1-bit        | Asynchronous active-high reset                   |
| `baud_clk_tick` | 1-bit        | 1 tick per oversampled baud clock period         |
| `tx_start`      | 1-bit        | Start transmission signal                        |
| `tx_data`       | DATA_BITS    | Parallel data to transmit                        |

### Outputs

| Signal         | Width | Description                               |
|----------------|-------|-------------------------------------------|
| `tx_done_tick` | 1-bit | High when data transmission is complete   |
| `tx`           | 1-bit | UART TX serial line                       |

---

## Internal Working

### 🔁 FSM States

| State     | Function                                 |
|-----------|------------------------------------------|
| `S_IDLE`  | Waits for `tx_start`                     |
| `S_START` | Sends start bit (0)                      |
| `S_DATA`  | Sends each data bit (LSB first)          |
| `S_PARITY`| Sends parity bit (if enabled)            |
| `S_STOP`  | Sends 1 or more stop bits (logic 1)      |

---

### Functional Details

- **Start Condition**: When `tx_start` is asserted, the FSM captures the `tx_data` input and begins transmission.
- **Baud Control**: All bit durations are controlled using `baud_clk_tick` with `BAUD_CLK_OVERSAMPLE_RATE` oversampling.
- **Data Transmission**: Data is shifted out LSB first at each baud clock tick.
- **Parity**:
  - If `PARITY_MODE = 1` (ODD): Sends odd parity (XOR of data bits inverted).
  - If `PARITY_MODE = 2` (EVEN): Sends even parity (XOR of data bits).
- **Stop Bits**: Transmits `STOP_BITS` number of logic 1s.
- **Completion**: After stop bits, `tx_done_tick` is asserted for one cycle.

---

## Output Behavior

- `tx` remains HIGH when idle.
- After a valid `tx_start`, the `tx` signal will go LOW (start bit), followed by data bits, optional parity bit, and stop bit(s).
- `tx_done_tick` will go HIGH for one cycle once the transmission completes.

---



## Ports Should Be Like This

Below is a clear Verilog-style port declaration that must be followed when implementing the `uart_tx` module:

```verilog
module uart_tx
#(
  parameter DATA_BITS                = 8,
  parameter STOP_BITS                = 1,
  parameter PARITY_MODE              = 1, // 0 = NONE, 1 = ODD, 2 = EVEN
  parameter BAUD_CLK_OVERSAMPLE_RATE = 16
)
(
  input  wire                 clk,            // System clock
  input  wire                 reset,          // Reset signal
  input  wire                 baud_clk_tick,  // 1 tick per OVERSAMPLE_RATE baud clks
  input  wire                 tx_start,       // Signal requesting transmission start
  input  wire [DATA_BITS-1:0] tx_data,        // Data to be transmitted
  output wire                 tx_done_tick,   // Transfer done signal
  output wire                 tx              // TX transmission wire
);
```

Ensure the ports are named and typed exactly as shown above to maintain consistency across the design.

---

## File Path for Implementation

The file should be created at:

```
/code/hw/src/cmn/uart/uart_tx.v
```

Make sure the implementation follows the above behavior and supports all configurations as described.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
