Modify the SystemVerilog testbench `sync_serial_communication_tb` to integrate the functionality of the checker to test the `sync_serial_communication_tx_rx` module. The testbench provided in the context already has stimulus generator for various test cases. The purpose of the testbench checker is to verify the functionality of the `sync_serial_communication_tx_rx` to ensure proper handling of data transmission and reception scenarios and confirm that the computed results match the expected outputs as per the design specification.

## Design Specification:

The behavior of a `sync_serial_communication_tx_rx` data transmission happens based on different selection (`sel`) mode. The TX block of the design converts parallel data into a serial format based on the `sel` input and RX block captures incoming serial data and reconstructs it into the specified parallel data based on the `sel` input. The final module captures parallel data and outputs parallel data selected from `data_in` based on `sel` input as described below.

- **3'b000:** Zero-bit data transmission.
- **3'b001:** 8-bit data transmission.
- **3'b010:** 16-bit data transmission.
- **3'b011:** 32-bit data transmission.
- **3'b100:** 64-bit data transmission.

## Testbench Requirements
**Input:**

- `data_in([63:0])`: Input data to the transmitter (TX).
- `clk(1-bit)`: Clock signal that runs at a 50:50 duty cycle. Design works on the Active posedge of clk.
- `reset_n(1-bit)`: Active LOW asynchronous reset.
- `sel ([2:0])`: Controls the data width for the transmitter (TX).

**Outputs:**

- `data_out([63:0])`: Output data from the receiver (RX).
- `done (1-bit)`: A HIGH in this signal for one clock cycle represents the availability of the stable result of the receiver (RX), default value is 1'b0.
- `parity_error(1-bit)`: Signal indicating the parity error that occurred during the transmission.

**Internal signals:**
- `expected_data_out([63:0])`: used for the verification to compare the `data_in`.

**Example:**

- `data_in([63:0]) = 64'h2a5c, sel([2:0]) = 3'b010`, for the transmitter (TX).
- `data_out([63:0]) = 64'h2a5c` from the receiver(RX).
- `done(1-bit) = 1'b1`.
- `parity_error(1-bit) = 1'b0`.

## Checker Requirements
- DUT instantiation as `uut`.
- **Drive_data Task:**
    - Compute the `expected_data_out` based on the `sel` and `data_in`. 
    - **Assert:** If `done == 1`, then `data_out == expected_data_out` and verify the  TX block `parity == ^data_in([63:0])`
    - Log results (pass/fail) for each test vector.
- After every transaction `reset_n`(Active Low asynchronous reset) should be applied to initialize the internal registers.
- Ensure that the checker operates on all the stimulus-generated test cases. Complete the simulation once all test cases are verified.

## Deliverables
Provide a modified SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `sync_serial_communication_tx_rx` module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
