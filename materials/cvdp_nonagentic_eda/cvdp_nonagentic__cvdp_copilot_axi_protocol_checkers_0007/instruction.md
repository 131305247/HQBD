Develop a **SystemVerilog testbench checker** to validate the **AXI Write request compliance** of the **`axi_write_dut`** module. The testbench must serve as a **range checker**, ensuring that the DUT correctly enforces **address, ID, size, length, and strobe constraints** in an AXI write transaction. The testbench must generate **input transactions** covering all AXI Write request scenarios and implement checker logic to verify the DUT’s correctness based on expected behavior.

---

## **Design Details**  

### **1. Functional Behavior**  

The **AXI Write request interface** allows a master to send write requests to a memory-mapped peripheral. The DUT **`axi_write_dut`** processes incoming requests and forwards them unchanged to the monitoring logic.

#### **1.1 Parameters**  
- `ADDRESS_WIDTH` = 64 → Defines the **physical** width of the address signal.  
- `ID_WIDTH` = 8 → Defines the **physical** width of the ID field.  
- `DATA_WIDTH` = 32 → Specifies the **data width** for write transactions.  
- `LOGICAL_ADDRESS_WIDTH` = 32 → Defines the **logical** width of the address signal.  
- `LOGICAL_ID_WIDTH` = 4 → Defines the **logical** portion of the ID field that is valid.  
- `SUPPORTS_NARROW_BURST` → Determines whether transfer sizes less than `NATURAL_SIZE` are allowed.  
- `ENABLE_AXI3` → If enabled, **upper 4 bits of `aw_len_out` must remain zero**.  

#### **1.2 Input Ports**  
- `clk`: Clock signal controlling data transfer.  
- `aw_valid_in`: Indicates a valid write address request.  
- `aw_addr_in [ADDRESS_WIDTH-1:0]`: Write address request.  
- `aw_id_in [ID_WIDTH-1:0]`: Transaction ID associated with the request.  
- `aw_size_in [2:0]`: Specifies the number of bytes in each transfer within the burst.  
- `aw_len_in [7:0]`: Number of transfers in the burst transaction.  
- `w_valid_in`: Indicates that valid write data is available.  
- `w_strb_in [(DATA_WIDTH/8)-1:0]`: Write a strobe signal indicating which bytes of `w_data` are valid.  

#### **1.3 Output Ports**  
- `aw_valid_out`: Write request valid signal propagated to the next stage.  
- `aw_addr_out [ADDRESS_WIDTH-1:0]`: Forwarded write address request.  
- `aw_id_out [ID_WIDTH-1:0]`: Forwarded transaction ID.  
- `aw_size_out [2:0]`: Forwarded transfer size.  
- `aw_len_out [7:0]`: Forwarded burst length.  
- `w_valid_out`: Write data valid signal.  
- `w_strb_out [(DATA_WIDTH/8)-1:0]`: Forwarded write strobe signal.  
- `aw_ready`: Indicates DUT readiness to accept address transactions.  
- `w_ready`: Indicates DUT readiness to accept write transactions.  

---

## **Testbench Structure**  

### **1. Clock Generation**  
- Generate a **100 MHz clock** (`clk`) by toggling it **every 5 ns** (`CLK_PERIOD/2 = 5 ns`).  

### **2. Reset Sequencing**  
- Ensure **proper reset behavior** before initiating test sequences.  

### **3. AXI Write Stimulus Generation**  
- Generate **valid and invalid** AXI Write transactions for verification.  

### **4. Checker Implementation**  
- Implement assertion-based checkers to verify:  
  - **Address validity** (`aw_addr_out` should not exceed `LOGICAL_ADDRESS_WIDTH`).  
  - **ID validity** (`aw_id_out` must remain within `LOGICAL_ID_WIDTH`).  
  - **Transfer size correctness** based on `SUPPORTS_NARROW_BURST`.  
  - **Burst length constraints** based on AXI3 protocol.  
  - **Write strobe constraints** ensuring only valid bits are asserted.  

---

## **Test Scenarios**  

### **Scenario 1: Valid Write Request**  
- Generate a **correct write transaction** within AXI constraints.  
- Expect all outputs to propagate correctly without triggering any assertion failures.  

### **Scenario 2: Address Field Exceeding Allowed Range (Bug 0)**  
- Assign an **out-of-range address** in `aw_addr_in` (bit exceeding `LOGICAL_ADDRESS_WIDTH`).  
- Expect the checker to flag an **address range violation**.  

### **Scenario 3: ID Field Exceeding Allowed Range (Bug 1)**  
- Assign an **out-of-range ID** in `aw_id_in` (bit exceeding `LOGICAL_ID_WIDTH`).  
- Expect the checker to flag an **ID range violation**.  

### **Scenario 4: Transfer Size Violation (Bug 2)**  
- Provide an `aw_size_in` value **greater than `NATURAL_SIZE`** when `SUPPORTS_NARROW_BURST=1`.  
- Expect the checker to raise a **size violation error**.  

### **Scenario 5: AXI3 Length Restriction Violation**  
- Set `aw_len_in` with **top 4 bits nonzero** when `ENABLE_AXI3 = 1`.  
- Expect the checker to flag a **burst length violation**.  

### **Scenario 6: Write Strobe Violation**  
- Assign bits outside the valid range in `w_strb_in`.  
- Expect the checker to flag an **invalid strobe bit error**.  

---

## **Simulation Control**  
- Use `$display` statements to track test case execution.  
- Print `"All AXI Write range checks passed successfully."` if all cases pass.  
- Terminate the simulation with an `$error` message if any protocol violation occurs.  

---

Develop a **testbench** that:  
- Generates **stimulus** to drive valid and invalid AXI Write transactions.  
- Implements **checkers** to verify DUT compliance with AXI protocol constraints.  
- Reports **violations via `$error` messages** for incorrect address, ID, size, burst length, or strobe settings.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
