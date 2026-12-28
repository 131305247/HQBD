Modify the SystemVerilog testbench `sync_serial_communication_tb` to integrate the functionality of the checker to test the `sync_serial_communication_tx_rx` module. The testbench provided in the context already has stimulus generator for various test cases. The purpose of the testbench checker is to verify the functionality of the` sync_serial_communication_tx_rx` to ensure proper handling of data transmission and reception scenarios and confirm that the computed results match the expected outputs as per the design specification.

## Design Specification
The behavior of `sync_serial_communication_tx_rx` data transmission happens based on different selection (`sel`) mode. The TX block of the design converts parallel data into a serial format based on the `sel` input and RX block captures incoming serial data and reconstructs it into the specified parallel data based on the `sel` input. Computes parity for transmitted data. Checks parity upon reception. The final module captures parallel data and outputs parallel data selected from `data_in` based on `sel` input as described below.

- **3'b000:** Zero-bit data transmission.
- **3'b001:** 8-bit data transmission.
- **3'b010:** 16-bit data transmission.
- **3'b011:** 32-bit data transmission.
- **3'b100:** 64-bit data transmission.

## Testbench Requirements

**Inputs:**

- `clk (1-bit)`: Clock signal with a 50:50 duty cycle (rising edge active).
- `reset_n (1-bit)`: Active-Low synchronous reset. 
- `sel (3-bit)`: Determines the data size for transmission.
- `data_in ([63:0])`: Input data for transmission.

**Outputs:**

- `done (1-bit)`: Indicates completion of data transmission.
- `data_out ([63:0])`: Received data output.
- `parity_error (1-bit)`: Indicates if a parity error was detected.

**Internal Signals for Verification:**

- `expected_data_out ([63:0])`: Stores the expected output after transmission.
- `expected_parity (1-bit)`: Stores the expected parity of transmitted data.

## Checker Requirements

- DUT Instantiation as uut.
- **Task drive_byte:**
    - Computes `expected_data_out` and `expected_parity` based on the selected mode (`sel=3'b001`).
        - `expected_data_out = data_in[7:0]` (Extracts least significant 8 bits).
        - `expected_parity = ^data_in[7:0]` (Computes even parity using XOR).
    - **Assert:** ((`data_out` == `expected_data_out`)&& (`expected_parity` == ^`data_out`))
    - Log results(pass/fail) for each test vector with a detailed message.
- **Task drive_half_word:**
    - computes `expected_data_out` and `expected_parity` based on the selected mode (`sel=3'b010`).
        - `expected_data_out = data_in[15:0]` (Extracts least significant 16 bits).
        - `expected_parity = ^data_in[15:0]` (Computes even parity).
    - **Assert:** ((`data_out` == `expected_data_out`)&& (`expected_parity` == ^`data_out`))
    - Log results(pass/fail) for each test vector with a detailed message.
- **Task drive_word:**
    - computes `expected_data_out` and `expected_parity` based on the selected mode (`sel=3'b011`).
        - `expected_data_out = data_in[31:0]` (Extracts least significant 32 bits).
        - `expected_parity = ^data_in[31:0]` (Computes even parity).
    - **Assert:** ((`data_out` == `expected_data_out`)&& (`expected_parity` == ^`data_out`))
    - Log results(pass/fail) for each test vector with a detailed message.
- **Task double_word:**
    - computes `expected_data_out` and `expected_parity` based on the selected mode (`sel=3'b011`).
        - `expected_data_out = data_in[63:0]` (Extracts full 64-bit data).
        - `expected_parity = ^data_in[63:0]` (Computes even parity).
    - **Assert:** ((`data_out` == `expected_data_out`)&& (`expected_parity` == ^`data_out`))
    - Log results(pass/fail) for each test vector with a detailed message.

## Deliverables
Provide a modified SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the ` sync_serial_communication_tx_rx` module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
