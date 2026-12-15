Create a **SystemVerilog testbench checker** with detailed stimulus to test that checker and to validate the `apb_dsp_unit` module by applying exhaustive test scenarios. The module serves as an APB interface for configuring internal registers. These registers specify which memory addresses are used for arithmetic operations (addition or multiplication). The computed result is then made available through a designated register. The testbench should ensure:

- Comprehensive **input stimulus** generation covering all possible cases.
- **Checker generation** of the FSM output.

---
## Instantiation

Name the instance of the RTL as **dut**.

## **RTL Parameter Inputs - Outputs and Functional behaviour**

---

### Register Descriptions

1. **`r_operand_1`**  
   - **Address:** 0x0  
   - **Function:** Holds the memory address of the first operand.

2. **`r_operand_2`**  
   - **Address:** 0x1  
   - **Function:** Holds the memory address of the second operand.

3. **`r_Enable`**  
   - **Address:** 0x2  
   - **Values:**  
     - `0`: DSP disabled  
     - `1`: Addition mode  
     - `2`: Multiplication mode  
     - `3`: Data Writing mode  

4. **`r_write_address`**  
   - **Address:** 0x3  
   - **Function:** Specifies the address in memory where data will be written.  
   - **Default Value:** 0x00000000  
   - **Usage:** If `r_Enable` = 3, the data in the `r_write_data` register is written to the address specified by this register.

5. **`r_write_data`**  
   - **Address:** 0x4  
   - **Function:** Specifies the data to be written into memory.  
   - **Default Value:** 0x00000000  
   - **Usage:** If `r_Enable` = 3, the data in this register is written to the address specified by `r_write_address`.

---

### APB Interface: 
#### Clock & Reset Signals
- `pclk`: APB clock input for synchronous operations.  
- `presetn`: Active-low asynchronous reset signal for system initialization.

#### APB Signals
- `paddr` (input, 10 bits): Address bus for accessing internal CSR registers and Memory.  
- `pselx` (input): APB select signal, indicating CSR and Memory selection.  
- `penable` (input): APB enable signal, marking transaction progression.  
- `pwrite` (input): Write-enable signal, distinguishing read from write operations, high for write and low for read operation.
- `pwdata` (input, 8 bits): Write data bus for sending data to CSR registers and Memory.  
- `pready` (output, reg): Ready signal, indicating the completion of a transaction.  
- `prdata` (output, reg, 8 bits): Read data bus for retrieving data.  
- `pslverr` (output, reg): Error signal for invalid addresses or unsupported operations.

### SRAM Interface:
- `sram_valid`: At positive edge of this signal, data in `r_write_data` is latched to address in `r_write_address`.

---

### APB Protocol

1. **Read Operations**  
   - In the **READ_STATE**, drive `prdata` with the register value corresponding to `paddr`.
   - After operation, return to **IDLE**.

2. **Write Operations**  
   - In the **WRITE_STATE**, update the register selected by `paddr` with `pwdata`.  
   - After updating the register, return to **IDLE**.

3. **Reset Behavior**  
   - When `presetn` is deasserted (active-low), reset all outputs and internal registers to their default values:
     - Set `pready` and `pslverr` to 0.  
     - Clear `prdata`.  
     - Initialize `r_operand_1`, `r_operand_2`, `r_Enable`, `r_write_address`, and `r_write_data` to 0.

---

### Functional Behavior

1. **APB Interface Control**  
   - Memory is accessed via the APB interface.  
   - The operational mode is controlled by **`r_Enable`**:
     - **Default (0x0):** DSP is disabled.  
     - **Write Mode (0x3):** Data can be written to memory.  
     - **Addition Mode (0x1):** Values at the addresses specified by **`r_operand_1`** and **`r_operand_2`** are added. The result is stored at address **0x5**.  
     - **Multiplication Mode (0x2):** Values at the addresses specified by **`r_operand_1`** and **`r_operand_2`** are multiplied. The result is stored at address **0x5**.  
   - To read computed data directly via APB, use address **0x5** and retrieve it through **`PRDATA`**.

2. **Error Handling**  
   - If a read or write operation is attempted on an address outside the defined registers, **`PSLVERR`** is driven high (`1'b1`).

3. **Wait States**  
   - This design does not support wait states. All APB read/write operations complete in two clock cycles, with **`PREADY`** always driven high (`1'b1`).

4. **Memory Interface**  
   - A 1 KB SRAM module serves as the memory.

**Note:** Addresses from **0x00** to **0x05** are reserved for configuration registers.

## Test Bench Requirements

### Stimulus and checker Generation

### 1. Reset and Initialization

#### Test Steps

| **Test Step** | **Stimulus**                                                                   | **Expected Module Output**                                                                                                                                                  |
|---------------|--------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **1.1**       | - Assert `presetn = 0` for at least 2 clock cycles while `pclk` runs normally. | - After reset, module outputs should be quiet: <br> • `PREADY = 0` (or deasserted) <br> • `PSLVERR = 0` <br> • `PRDATA = 0`                                                 |
| **1.2**       | - Deassert `presetn = 1` to release reset.                                     | - The module begins normal operation. <br> • `PREADY` will be high on valid transactions. <br> • **Do not issue APB read transactions to memory immediately after reset.**  |

> **Note:** Unwritten memory addresses (and registers with default values) are not read because their data is considered corrupted or undefined.

### 2. APB Write Stimulus

All write transactions follow proper APB handshakes (with `PSELX`, `PENABLE`, etc.). Subsequent reads to verify a write occur only on locations that have been written._

| **Test Step** | **Stimulus**                                                                                         | **Expected Module Output**                                                                                                                 |
|---------------|------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------|
| **2.1**       | Write operation to a valid register (e.g., address `0x0` with `PWDATA = 0xAA`).                      | - Transaction completes with: <br> • `PREADY = 1` <br> • `PSLVERR = 0`                                                                     |
| **2.2**       | Write to another valid register (e.g., address `0x1` with `PWDATA = 0x55`).                          | - Transaction finishes with `PREADY = 1` and `PSLVERR = 0`.                                                                                |
| **2.3**       | Rapid consecutive writes (addresses `0x0`, `0x1`, `0x2`, etc.) using valid APB handshakes.           | - Each write transaction completes with `PREADY = 1` and no error (`PSLVERR = 0`).                                                         |
| **2.4**       | Write to an invalid register address (e.g., `paddr = 0x6` or any address greater than `0x5`).        | - Transaction completes with `PREADY = 1` and signals an error: `PSLVERR = 1`.                                                             |
| **2.5**       | Write an unsupported mode value (e.g., writing `0x04` to the mode register).                         | - Although the module may accept the value, subsequent related transactions might show abnormal behavior. <br> • `PSLVERR` may be flagged. |

---

### 3. APB Read Stimulus

Read transactions are only performed on registers and memory locations that have been previously written to._

| **Test Step** | **Stimulus**                                                                                          | **Expected Module Output**                                                                                                  |
|---------------|-------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------|
| **3.1**       | Read from a valid register (e.g., address `0x0`) **after it has been written**.                       | - The module drives `PRDATA` with the value last written (e.g., `0xAA`). <br> • `PREADY = 1` and `PSLVERR = 0`.             |
| **3.2**       | Back-to-back reads from the same valid register (e.g., two consecutive reads from address `0x0`).     | - `PRDATA` remains constant between transactions. <br> • Each transaction completes with `PREADY = 1` and `PSLVERR = 0`.    |
| **3.3**       | Read from a sequence of valid registers (e.g., addresses `0x0`, `0x1`, `0x2`) that have been written. | - `PRDATA` reflects the correct values based on prior writes. <br> • `PREADY = 1` and `PSLVERR = 0` for each transaction.   |
| **3.4**       | Read from a register holding computed results (e.g., address `0x5` after an arithmetic operation).    | - `PRDATA` shows the computed result. <br> • `PREADY = 1` and `PSLVERR = 0`.                                                |
| **3.5**       | Attempt a read from an invalid register (e.g., `paddr = 0x6`).                                        | - Transaction returns with `PSLVERR = 1` and `PRDATA` is undefined or zero.                                                 |
| **3.6**       | **Do not read** from memory addresses that have not been written.                                     | - No read operation is issued, avoiding corrupted data.                                                                     |

> **Important:** APB reads on memory are performed only after a valid write.

---

### 4. DSP Arithmetic Stimulus

Arithmetic tests use APB transactions to trigger computations. Reads for the computed result at address `0x5` occur only after a valid arithmetic operation is triggered._

#### 4.1 Addition Mode

| **Test Step**   | **Stimulus**                                                                                                                | **Expected Module Output**                                                                                               |
|-----------------|-----------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **4.1.1**       | Set mode to addition by writing `0x01` to the mode register.                                                                | - Write completes with `PREADY = 1` and `PSLVERR = 0`.                                                                   |
| **4.1.2**       | Perform memory writes (via write mode) to two specific memory addresses (as set by the operand registers) with valid data.  | - APB writes complete correctly (verified by `PREADY = 1` and `PSLVERR = 0`).                                            |
| **4.1.3**       | Trigger the arithmetic operation by writing to the mode register.                                                           | - The computed result becomes available externally at address `0x5`.                                                     |
| **4.1.4**       | Read from address `0x5` **after the arithmetic operation is complete**.                                                     | - `PRDATA` outputs the sum (e.g., if memory held `0x11` and `0x22`, then `PRDATA = 0x33`).                               |
| **4.1.5**       | Test with boundary values (values that could cause overflow).                                                               | - `PRDATA` reflects the sum, showing any overflow behavior (e.g., `0xFF + 0x01` may yield `0x00` if truncated to 8-bit). |

#### 4.2 Multiplication Mode

| **Test Step**   | **Stimulus**                                                                                                       | **Expected Module Output**                                                                             |
|-----------------|--------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------|
| **4.2.1**       | Set mode to multiplication by writing `0x02` to the mode register.                                                 | - Write completes with `PREADY = 1` and `PSLVERR = 0`.                                                 |
| **4.2.2**       | Perform memory writes to two valid memory addresses (as indicated by the operand registers) with specified data.   | - Memory write transactions complete normally.                                                         |
| **4.2.3**       | Trigger the multiplication operation by writing to the mode register.                                              | - The computed product is made available at address `0x5`.                                             |
| **4.2.4**       | Read from address `0x5` to capture the multiplication result.                                                      | - `PRDATA` shows the product (e.g., if data values are `0x05` and `0x06`, then `PRDATA = 0x1E`).       |
| **4.2.5**       | Test edge cases with data that might cause overflow.                                                               | - `PRDATA` shows the computed product with any defined overflow behavior.                              |

---

### 5. Memory Write Stimulus

_Memory write tests use APB write mode. Reads are issued **only after a valid write** has been performed._

| **Test Step** | **Stimulus**                                                                                                      | **Expected Module Output**                                                                                                        |
|---------------|-------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------|
| **5.1**       | Set the module to write mode and issue a write to a valid memory address (e.g., address `0x20` with data `0xAB`). | - Write transaction completes with `PREADY = 1` and `PSLVERR = 0`. <br> • A subsequent read (if supported) should return `0xAB`.  |
| **5.2**       | Write to boundary memory addresses (e.g., `0x00` and `0x3FF`), and only read these addresses after writing.       | - Both transactions complete with `PREADY = 1` and `PSLVERR = 0`. <br> • Subsequent reads confirm expected data.                  |
| **5.3**       | Attempt to write to an out-of-range memory address (e.g., `r_write_address = 0x400` or `0x401`).                  | - Transaction results in `PSLVERR = 1` and no write is applied.                                                                   |

---

### 6. Error Condition Stimulus

These cases intentionally violate protocol or access rules to verify error signaling via external outputs.

| **Test Step** | **Stimulus**                                                                                                   | **Expected Module Output**                                                                                                     |
|---------------|----------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------|
| **6.1**       | Write using an invalid mode value (e.g., writing `0x04` or `0x07` to the mode register).                       | - Write completes with `PREADY = 1`, but subsequent operations may reflect abnormal behavior. <br> • `PSLVERR` may be flagged. |
| **6.2**       | Issue an APB read/write without proper handshake signals (e.g., omitting `PENABLE` after `PSELX`).             | - Transaction does not complete correctly, resulting in no valid `PRDATA` and possible protocol errors.                        |
| **6.3**       | Attempt a write to a valid register using an out-of-range address (e.g., `paddr > 0x5`).                       | - Module returns `PSLVERR = 1` while `PREADY` remains high, indicating error detection.                                        |

---

### 7. Stress and Concurrency Stimulus

Rapid sequences test external outputs under stress, ensuring only valid addresses with written data are read.

| **Test Step** | **Stimulus**                                                                                                                     | **Expected Module Output**                                                                                                        |
|---------------|----------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------|
| **7.1**       | Rapidly issue a mix of valid and invalid APB transactions (reads and writes) **only on addresses known to contain valid data**.  | - Valid transactions complete with `PREADY = 1` and correct `PRDATA` on reads. <br> • Invalid transactions produce `PSLVERR = 1`. |
| **7.2**       | Continuously toggle the mode (disabled, addition, multiplication, write, invalid) while issuing transactions.                    | - Module outputs corresponding results or errors as each mode is exercised.                                                       |
| **7.3**       | Randomize APB signal timing (within protocol limits) to simulate back-to-back operations.                                        | - Module continues to correctly produce `PREADY`, `PRDATA`, and `PSLVERR` based on transaction validity.                          |

---

### 8. Full Coverage Stimulus

_This set ensures every externally observable behavior is exercised while reading only from locations that have been explicitly written._

| **Test Step** | **Stimulus**                                                                                                                        | **Expected Module Output**                                                                                   |
|---------------|-------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------|
| **8.1**       | Execute APB transactions to every register address (`0x0` to `0x5`) in write and subsequent read operations (only after writing).   | - For valid addresses, each transaction yields `PREADY = 1` and `PSLVERR = 0` with expected `PRDATA` values. |
| **8.2**       | Issue APB transactions across the memory range, ensuring each memory address read is preceded by a valid write.                     | - Valid memory reads (post-write) produce correct data; out-of-range accesses produce `PSLVERR = 1`.         |
| **8.3**       | Include arithmetic tests (addition and multiplication) with boundary data written before reading the result from `0x5`.             | - `PRDATA` shows the arithmetic result with any defined overflow behavior.                                   |

---

### 9. Additional Specific Test Cases

#### 9.1 Full Bit Toggling via External Reads

| **Test Step**   | **Stimulus**                                                                                        | **Expected Module Output**                                                                           |
|-----------------|-----------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------|
| **9.1.1**       | Write `0xFF` to each valid register via APB writes, then read them back (only after writes).        | - Reads yield `PRDATA = 0xFF` for each register.                                                     |
| **9.1.2**       | Similarly, write `0x00` to registers and read them back after the write.                            | - All reads yield `PRDATA = 0x00`.                                                                   |

#### 9.2 Memory Boundary Testing via External Interface

| **Test Step** | **Stimulus**                                                                                                         | **Expected Module Output**                                                                           |
|---------------|----------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------|
| **9.2.1**     | Write to the maximum valid memory address (e.g., `r_write_address = 0x3FF`) using a valid APB write, then read back. | - Transaction completes with `PREADY = 1` and no error; subsequent read confirms the data.           |
| **9.2.2**     | Attempt a write to an out-of-range memory address (e.g., `r_write_address = 0x401`).                                 | - Transaction results in `PSLVERR = 1` and no data is written.                                       |

#### 9.3 Repeated Reset During Operation

| **Test Step** | **Stimulus**                                                                                        | **Expected Module Output**                                                                           |
|---------------|-----------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------|
| **9.3.1**     | During a sequence of transactions, assert `presetn = 0` briefly and then deassert it again.         | - Immediately after reset, outputs revert to default (`PRDATA = 0`, `PREADY = 0`, `PSLVERR = 0`).    |
| **9.3.2**     | Resume APB transactions only on addresses that have been explicitly written post-reset.             | - Valid transactions perform as expected (with `PREADY = 1` and no errors).                          |

#### 9.4 Out-of-Range Read

| **Test Step** | **Stimulus**                                                                                                            | **Expected Module Output**                                                                           |
|---------------|-------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------|
| **9.4.1**     | After an invalid write to a non-existent register, issue a read from that out-of-range address (e.g., `paddr = 0x401`). | - Read returns `PRDATA` as undefined or zero with `PSLVERR = 1`, confirming the error condition.     |

---

## Simulation
- Reset the dut and initialize inputs.
- Apply the test cases sequentially.
- Log errors if any discrepancies are found between dut outputs and the model.

## Deliverables
Provide the complete SystemVerilog testbench code with:
1. dut instantiation.
2. Implement a behavioral model to replicate the expected functionality.
3. Test scenarios validating the dut against the expected behavior.
4. Compare the outputs from the DUT with the model using checkers
5. Log messages indicating pass/fail status for each test case.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
