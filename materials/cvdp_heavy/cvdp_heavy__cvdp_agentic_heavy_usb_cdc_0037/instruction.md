The `/code/usb_cdc/sie.v` module, which implements the USB 2.0 full-speed Serial Interface Engine (SIE), is **failing all verification test cases** under simulation. The module does not behave as a compliant USB SIE and does not handle low-level packet management, transaction sequencing, or bus protocol as required by the USB 2.0 specification.

The instantiation and integration of the `/code/usb_cdc/phy_rx.v` and `/code/usb_cdc/phy_tx.v`  submodules within SIE are incorrect . Critical signals (such as data, valid, error, enable, and physical line controls) are not properly connected between SIE and its PHY submodules, resulting in broken RX/TX datapaths and non-functional protocol logic.

---

### **Key Failure Symptoms**

* **Packet Recognition/Decoding**: SIE fails to identify or decode incoming USB packets correctly; valid packets are ignored, misrouted, or cause protocol errors.
* **Transaction Sequencing**: State machine (`phy_state_q`) stuck in IDLE or non-compliant states; SIE does not properly handle token, data, handshake, or SOF transactions.
* **CRC Generation/Checking**: Token and data CRCs are either not calculated/checked, or always indicate error, causing loss of valid packets.
* **PID Handling**: PID generation and decoding broken; SIE does not recognise/produce correct token/data/handshake PIDs.
* **Data Path Errors**: `out_data_o` and `out_valid_o` never assert valid payloads during OUT/SETUP; `in_req_o`, `in_ready_o`, `in_data_ack_o` stuck or not in sync with IN transfers.
* **Bus Reset Handling**: `bus_reset_o` never asserts or de-asserts; device fails to recognise USB resets, or SIE remains in RESET state indefinitely.
* **Endpoint Address/Frame Handling**: `endp_o` and `frame_o` are always zero or never update; SIE fails to track the last token/endpoint or SOF frame number.
* **Stall and Error Management**: `out_err_o`, `stall_i`, and handshake generation broken; SIE does not signal or handle protocol violations.
* **Clock Gating/Ready Signals**: All state and output signals (`out_ready_o`, `in_ready_o`, etc.) are not updated on the correct gated clock cycles.
* **Submodule Integration**: `phy_rx` and `phy_tx` not properly instantiated or connected; SIE does not correctly manage RX/TX enable, pull-ups, or D+/D- line controls.
* **Reset and Initialisation**: All internal registers and FSMs do not return to valid idle states on reset or after bus reset.
* **Assertions**: Built-in assertions (e.g., PID inverse) frequently fail, indicating packet format errors or logic bugs.

---

## **Required Debug and Correction Actions**

---

### **USB Packet Recognition and Decoding**

* Ensure all token, data, handshake, and SOF packets are recognised per USB 2.0 spec.
* Correctly decode and verify PIDs, address, endpoint, frame number, and data payload.
* Properly check CRCs for both tokens and data; only accept packets with valid CRCs.

---

### **State Machine and Transaction Sequencing**

* Fully implement and verify PHY and protocol FSMs for all USB transaction types (IDLE, RX, TX, handshake, EOP).
* Transition between states according to valid protocol events, including packet boundaries, handshakes, and errors.
* Synchronize state transitions to `clk_gate_i` and respect clock gating.

---

### **CRC, PID, and Data Path Handling**

* Calculate and verify CRC5/CRC16 for all received packets; generate correct CRCs for transmitted data.
* Correctly recognise, decode, and generate all PID types for both IN/OUT/SETUP/handshake and SOF transactions.
* Drive `out_data_o`, `out_valid_o`, `in_req_o`, `in_ready_o`, `in_data_ack_o`, `setup_o` according to valid USB transaction flow.

---

### **Bus Reset, Endpoint, and Frame Handling**

* Detect SE0 bus conditions and timeouts to assert `bus_reset_o` per USB spec.
* Update `endp_o` and `frame_o` upon valid token and SOF packets.
* Handle USB attach, detach, and reset, initialising all SIE and endpoint state correctly.

---

### **Error, Stall, and Timeout Management**

* Assert `out_err_o` and generate STALL/NAK/ACK handshakes on protocol errors or unsupported transactions.
* Handle endpoint STALL and NAK requests as per input signals and protocol requirements.

---

### **Clock, Gating, and Reset Logic**

* Ensure all sequential logic (registers, FSMs) update only on valid `clk_gate_i` pulses.
* On any reset (`~rstn_i` or `bus_reset`), initialise all SIE and endpoint state machines, registers, and outputs to legal idle values.

---

### **Submodule and Output Integration**

* Properly connect and drive all PHY interface signals (`phy_rx`, `phy_tx`, `dp_pu_o`, `tx_en_o`, `dp_tx_o`, `dn_tx_o`).
* Propagate all required endpoint, frame, and status information to upper and lower modules.

---

## **Expected Behaviour After Correction**

* SIE recognises, decodes, and sequences all USB 2.0 full-speed packets and transactions, including SETUP, IN, OUT, SOF, and handshakes.
* Device responds to host requests, supports proper enumeration, and tracks endpoint/frame states as required.
* All state machines, CRCs, and PIDs operate per USB 2.0 protocol.
* All errors, resets, and protocol exceptions are correctly detected and handled, with compliant output signalling.
* SIE submodules (`phy_rx`, `phy_tx`) are fully integrated and function correctly in both normal and error scenarios.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
