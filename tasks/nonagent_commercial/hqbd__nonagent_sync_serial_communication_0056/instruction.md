Can you generate SystemVerilog assertions to validate the behavior and specifications of the `sync_serial_communication_tx_rx `module, which integrates a `tx_block`, `rx_block`, and `onebit_ecc`. The module details and design requirements for assertion development are outlined below.

## Specifications  

**Interface:**

**Parameters:** 
- `DATA_WIDTH` (default: 8): Width of input and output data.  
- `CODE_WIDTH`: Encoded width for ECC (`DATA_WIDTH + $clog2(DATA_WIDTH + 1)`).  

**Inputs:** 
- `clk`: Clock signal with a 50:50 duty cycle, active on the rising edge.  
- `reset_n`: Active-low asynchronous reset signal.  
- `sel [2:0]`: Selection signal for TX block.  
- `data_in([DATA_WIDTH-1:0])`: Data input for TX block.  
- `received_1([CODE_WIDTH-1:0])`: Received encoded data.  
- `received_2([CODE_WIDTH-1:0])`: Second received encoded data.  

**Outputs:**  
- `data_out([DATA_WIDTH-1:0])`: Output data from RX block.  
- `done`: Signal indicating completion.  
- `parity_error`: Parity error flag.  
- `encoded_received_TX([CODE_WIDTH-1:0])`: Transmitted ECC-encoded output.  
- `encoded_2([CODE_WIDTH-1:0])`: ECC-encoded output from received data.  
- `error_detected_1`: ECC error detected in transmitter.  
- `error_corrected_1`: ECC error corrected in transmitter.  
- `error_detected_2`: ECC error detected in receiver.  
- `error_corrected_2`: ECC error corrected in receiver. 

## Module Overview
The `sync_serial_communication_tx_rx ` module integrates: 
- TX Block (`tx_block`): Serializes data_in, computes a parity bit, and transmits data serially.
- RX Block (`rx_block`): Receives and deserializes data while checking for parity errors.
- ECC Generator (`onebit_ecc`): Adds parity bits, detects, and corrects single-bit errors.

## Behavioral Specifications
**1. **Transmisson(`tx_block`)****
The `tx_block` serializes the `data_in` based on the `sel` input:
- `sel == 3'b000`: No transmission, `data_out` remains 0.
- `sel == 3'b001`: Transmits the 8 least significant bits.
- `sel == 3'b010`: Transmits the 16 least significant bits.
- `sel == 3'b011`: Transmits the 32 least significant bits.
- `sel == 3'b100`: Transmits the entire 64-bit data.
- A parity bit is computed as the XOR of all transmitted bits (^`data_in`).
- A done signal is asserted when transmission completes.

**2. **Reception(`rx_block`)****
- The `rx_block`receives serial data and reconstructs `data_out`.
- The `parity_error` flag is asserted if the received parity bit does not match the computed parity.
- The done signal is asserted once deserialization is complete.

**3. **One bit ECC(`onebit_ecc`)****
- Detects and Corrects single-bit errors (`error_corrected_1`, `error_corrected_2`).
- The RX block processes the received ECC data and reconstructs the original `data_out`.

## Assertion Requirements

**1.No ECC Error Detection When Encoded Data Matches**

- Ensures that if `encoded_2` matches `encoded_received_temp`, both `error_detected_2` and `error_corrected_2` must remain LOW

**2.ECC Data Integrity Check**

- Ensures that when `encoded_2` is equal to `encoded_received_temp`, the ECC-corrected output (`data_out`) must be identical to the original input (`data_in`).

 **3.Parity Check**

- Ensures that when `done` is HIGH and the parity of `data_in` matches the parity of `data_out`, the `parity_error` signal must remain LOW.

**4.TX Done Signal Correctness**
- The `done` signal in the TX module must be asserted HIGH when the bit count reaches zero for certain values of `sel` signal, namely `sel = 3b001` ,`sel = 3b010`, `sel = 3b011` and `sel = 3b100`.

**5.RX Data Stability During Reception**
- Ensures that `data_out` remains unchanged while the reception process is still ongoing when `done ` is LOW.

---
Can you add SystemVerilog assertions to this RTL design to validate all specified behaviors? Please ensure assertions provide clear error messages for simulation failures and follow industry standards for concise, effective verification.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
