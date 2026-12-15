Modify the SystemVerilog testbench `tb_ahb_ddr_bridge` to integrate the checker functionality to test the `ahb_ddr_bridge` module with `encrypt and decrypt IP` instantiated. The modified TB should carry the name `tb_ahb_ddr_bridge_enc_dec`. The testbench provided in the context already has stimulus generator for many test cases. The purpose of the `testbench checker` is to verify the functionality of the AHB bus write data to be written to DDR memory controller interface through DDR bridge and additional data `Fixed security key` check as per the given design specification.

## **Design Specification**:
The AHB to DDR Bridge acts as an interface between the Advanced High-Performance Bus (AHB) and DDR Memory (DRAM). It enables efficient data transfer from an AHB master (such as a CPU or DMA controller) to a DDR memory controller.

The `ahb_ddr_bridge_enc_dec` module has the following interface:

### Interface

#### Inputs

- `hclk(1-bit, Input)`: Positive-edge-triggered AHB clock signal 
- `hready(1-bit, Input)`: Positive-edge-triggered AHB Ready signal
- `hresetn(1-bit, Input)`: Asynchronous active LOW AHB reset signal. When asserted, the module resets its internal signals to zero
- `htrans(2-bit, Input)`: Active High AHB Transfer Type
- `hwdata(32-bit, Input)`: AHB Write Data
- `hsize(3-bit, Input)`:  Active High AHB Transfer Size
- `haddr(32-bit, Input)`: Address bus for accessing AHB Address
- `hwrite(1-bit, Input)`: AHB Write Enable (for writing to AHB slave)
- `ddr_rdata(32-bit, Input)`: DDR Read Data
- `ddr_ready(1-bit, Input)`: DDR Ready Signal

#### Outputs

- `hrdata(32-bit, Output)`: AHB Read Data
- `hresp(2-bit, Output)`: AHB Response
- `hreadyout(1-bit, Output)`: AHB Ready Output
- `ddr_clk(1-bit, Output)`: Positive-edge-triggered DDR clock signal
- `ddr_addr(32-bit, Output)`: DDR Address
- `ddr_wdata(32-bit, Output)`: DDR Write Data
- `ddr_wr(1-bit, Output)`: DDR Write Enable
- `ddr_rd(1-bit, Output)`: DDR Read Enable

## **Module Functionality**:
### Accepts `AHB` Transactions
- Supports AHB read and write transactions.
- Handles burst and single transfers.
- Manages control signals like `htrans`, `hwrite`, `hsize`, and `hburst`.

### Manages Data Flow to DDR Memory
- Converts `AHB` transactions into `DDR`-compatible transactions.
- Ensures data ordering and buffering when necessary.
- Maintains timing constraints for `DDR` memory access.

### Handles Response & Status
- Provides `hreadyout` to indicate when the bridge is ready for a new transaction.
- Generates `hresp` (response signal) to indicate OKAY (0) or ERROR (1).

### Encryption and Decryption Logic in RTL Implementation
- The `encryption` and `decryption` logic implemented in RTL for the `ahb_ddr_bridge_enc_dec` module follows `XOR-based encryption`, which is a form of `symmetric-key encryption` (`Fixed 128-bit Key`).
- This is a stream `cipher-like XOR-based` encryption, which is similar to a `One-Time Pad` (OTP).

### Encryption Logic 
- Performs the encryption process in one clock cycle for simplicity:

**Type of Encryption:**
- Type: Symmetric-key encryption
- Category: Substitution-based (XOR cipher)
- Security Level: moderate

**Inputs:**
- `clk` : System clock
- `resetn` : Active-low reset
- `data_in` : 32-bit plaintext input

**Output:**
- `data_out` : 32-bit encrypted output

### Decryption Logic
- Reverses the encryption process, ensuring the original plaintext is recovered correctly after reading from DDR memory.

**Inputs:**
- `clk` : System clock
- `resetn` : Active-low reset
- `data_in` : 32-bit encrypted input

**Output:**
- data_out : 32-bit decrypted output

### Integration
- Encryption (`encrypt_module`) is used before writing to DDR memory.
- Decryption (`decrypt_module`) is used after reading from DDR memory.
- The ahb_ddr_bridge_enc_dec module ensures that the encryption/decryption process is transparent to the AHB interface, meaning that software sees only the original plaintext data.

## **Checker Requirements**:
**Validation Logic**
    - Implement tasks that compare the actual output against expected results. 
    - Each task performs the required comparison between data send from AHB and data received on DDR interface after each transaction done.
    - Display results (pass/fail) for each test case. Provide success messages when expected and actual outputs match, and error messages when they don't.
    - End the simulation after all test cases are completed.

**Validation Checkers** :

1. Write Transaction Validations with enc (`ahb_write_with_enc` Task)
- Ensures correctness when writing data from AHB to DDR.
- Confirm data is latched into DDR correctly
- Check if write is acknowledged (hreadyout HIGH)
- Checking operation : (`if (hreadyout !== 1'b1`)  

2. Read Transaction Validations with enc(`ahb_read_with_enc` Task)
- Ensures correctness when reading data from DDR to AHB.
- Compare read data (hrdata) with expected written data
- Checking operation : (`if (read_data !== expected_data`)

3. Burst Write Validations with enc(`ahb_burst_write_with_enc` Task)
- Ensures correctness for burst writes( 4 incremental addresses), where multiple words are written in a sequence.
- Check each burst write data written in DDR write memory.
- Checking operation : (`DDR WRITE: Addr = 0x%h, Data = 0x%h`)

4. Burst Read Validations with enc(`ahb_burst_read_with_enc` Task)
- Ensures correctness for burst reads( 4 incremental addresses), where multiple words are written in a sequence.
- Check each burst read data read from DDR write memory.
- Checking operation : (`AHB READ SUCESS: Addr = 0x%h, Data = 0x%h`)

5. Verify Encryption Task (`verify_encryption`)
- Writes a known plaintext (32-bit data)
- Checks if the written data is encrypted before being sent to DDR.

6. Verify decryption Task (`verify_encryption`)
- Simulates a read from DDR with encrypted data.
- Ensures that the ahb_ddr_bridge_enc_dec correctly decrypts the data.
 
## Deliverables:
Provide a complete SystemVerilog testbench implementation that meets the above requirements and verifies the functionality of the `ahb_ddr_bridge_enc_dec` module.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
