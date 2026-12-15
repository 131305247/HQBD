Implement a top module called usb in /code/designs/usb/src/usb2p0_core.v. The module is a USB 1.1 full-speed (12 Mbps) device-side protocol engine with a memory-mapped interface. As part of its design, it should instantiate and connect the following existing submodules. I already have all the submodules implemented and tested in the same file. Could you make sure to edit it only to include the new top module and its connections, without changing the existing submodules?

---

###  Top Module: **`usb`**

* USB 1.1 full-speed (12 Mbps) device-side protocol engine with memory-mapped interface.
* Handles packet decoding, transmission, handshakes, endpoint control, and protocol state management.
* Interfaces with USB data lines (`rx_j`, `rx_se0`, `tx_en`, `tx_j`, `tx_se0`) and host CPU through control/status bus.

####  Instantiates:

* **`usb_recv`** — Decodes incoming USB data streams with NRZI, bit destuff, and CRC checking.
* **`usb_tx`** — Encodes USB data with sync, CRC16, and EOP for transmission.
* Implements internal FSM and token/state control logic to manage USB transactions and protocol flow.

---

###  Submodule: **`usb_recv`**

* Handles the complete USB receive pipeline, including bit-level processing and data extraction.

####  Instantiates:

* **`usb_recv_sm`** — FSM for PID decoding, byte alignment, and packet assembly.
* **`usb_clk_recovery`** — Generates a sample strobe from USB NRZI signal transitions.
* **`nrzi_decode`** — Converts NRZI-encoded signal back to NRZ (original data).
* **`usb_bit_destuff`** — Removes stuffed bits from received data per USB spec.
* **`usb_sync_detect`** — Detects the USB SYNC pattern to start packet capture.
* **`usb_reset_detect`** — Detects SE0 condition (both lines low) for USB reset signaling.
* **`multisample3/5`** — Majority vote digital filters for stabilizing noisy `rx_j` and `rx_se0`.

---

###  Submodule: **`usb_tx`**

* Manages USB data packet transmission, including sync, CRC, EOP generation, and bit stuffing.

####  Instantiates:

* **`usb_crc16`** — Generates CRC16 for data integrity during USB packet transmission.
* Contains FSM for transmit states: Sync, Run, CRC append, and EOP sequence.
* Drives `tx_j`, `tx_se0`, and `tx_en` directly based on packet contents and FSM.

---

###  Submodule: **`usb_ep` / `usb_ep_banked`**

* Implements endpoint-specific control logic for IN/OUT transfers.
* Tracks stall, setup, toggle bits, and full/empty flags for handshake response and data readiness.
* `usb_ep_banked` version includes dual banks for efficient ping-pong buffering.

---

###  Utility Modules (Used Internally):

* **`usb_crc5`** — Computes CRC5 for token packet verification.
* **`usb_crc16`** — Used in both `usb_tx` and `usb_recv` for data packet CRC.
* **`usb_clk_recovery`** — Recovers bit-level timing from USB line transitions.
* **`nrzi_decode`** — Decodes NRZI encoded data into standard NRZ format.
* **`usb_bit_destuff`** — Removes stuffed bits (after 6 consecutive 1s) in incoming stream.
* **`usb_sync_detect`** — Detects the SYNC byte (KJKJKJKK) that marks packet start.
* **`usb_reset_detect`** — Monitors SE0 condition to signal USB bus reset.
* **`multisample3` / `multisample5`** — Simple debounce filters for line stability on `rx_j` and `rx_se0`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
