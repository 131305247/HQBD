Develop a **SystemVerilog testbench checker** to validate the **AXI Read request compliance** of the **`axi_read_dut`** module. The testbench must serve as a **range checker**, ensuring that the DUT correctly enforces **address, ID, size, and length constraints** in an AXI read transaction. The testbench must generate **input transactions** covering all AXI Read request scenarios and implement checker logic to verify the DUT’s correctness based on expected behavior.

---

## **Design Details**  

### **1. Functional Behavior**  

The **AXI Read request interface** allows a master to send read requests to a memory-mapped peripheral. The DUT **`axi_read_dut`** processes incoming requests and forwards them unchanged to the monitoring logic.

#### **1.1 Parameters**  
- `ADDRESS_PHYS_WIDTH` = 16 → Defines the **physical** width of the address signal.  
- `ID_PHYS_WIDTH` = 8 → Defines the **physical** width of the ID field.  
- `LOGICAL_ADDRESS_WIDTH` = 8 → Defines the **logical** width of the address signal.  
- `LOGICAL_ID_WIDTH` = 4 → Defines the **logical** portion of the ID field that is valid.  
- `SUPPORTS_NARROW_BURST` → Determines whether transfer sizes less than `NATURAL_SIZE` are allowed.  
- `ENABLE_AXI3` → If enabled, **upper 4 bits of `ar_len_out` must remain zero**.  

#### **1.2 Input Ports**  
- `clk`: Clock signal controlling data transfer.  
- `ar_valid_in`: Indicates a valid read address request.  
- `ar_addr_in [ADDRESS_PHYS_WIDTH-1:0]`: Read address request.  
- `ar_id_in [ID_PHYS_WIDTH-1:0]`: Transaction ID associated with the request.  
- `ar_size_in [2:0]`: Specifies the number of bytes in each transfer within the burst.  
- `ar_len_in [7:0]`: Number of transfers in the burst transaction.  

#### **1.3 Output Ports**  
- `ar_valid_out`: Read request valid signal propagated to the next stage.  
- `ar_addr_out [ADDRESS_PHYS_WIDTH-1:0]`: Forwarded read address request.  
- `ar_id_out [ID_PHYS_WIDTH-1:0]`: Forwarded transaction ID.  
- `ar_size_out [2:0]`: Forwarded transfer size.  
- `ar_len_out [7:0]`: Forwarded burst length.  
- `ar_ready`: Indicates DUT readiness to accept read transactions.  

---

## **Testbench Structure**  

### **1. Clock Generation**  
- Generate a **100 MHz clock** (`clk`) by toggling it **every 5 ns** (`CLK_PERIOD/2 = 5 ns`).  

### **2. Reset Sequencing**  
- Ensure **proper reset behavior** before initiating test sequences.  

### **3. AXI Read Stimulus Generation**  
- Generate **valid and invalid** AXI Read transactions for verification.  

### **4. Checker Implementation**  
- Implement assertion-based checkers to verify:  
  - **Address validity** (`ar_addr_out` should not exceed `LOGICAL_ADDRESS_WIDTH`).  
  - **ID validity** (`ar_id_out` must remain within `LOGICAL_ID_WIDTH`).  
  - **Transfer size correctness** based on `SUPPORTS_NARROW_BURST`.  
  - **Burst length constraints** based on AXI3 protocol.  

---

## **Test Scenarios**  

### **Scenario 1: Valid Read Request**  
- Generate a **correct read transaction** within AXI constraints.  
- Expect all outputs to propagate correctly without triggering any assertion failures.  

### **Scenario 2: Address Field Exceeding Allowed Range (Bug 0)**  
- Assign an **out-of-range address** in `ar_addr_in` (bit exceeding `LOGICAL_ADDRESS_WIDTH`).  
- Expect the checker to flag an **address range violation**.  

### **Scenario 3: ID Field Exceeding Allowed Range (Bug 1)**  
- Assign an **out-of-range ID** in `ar_id_in` (bit exceeding `LOGICAL_ID_WIDTH`).  
- Expect the checker to flag an **ID range violation**.  

### **Scenario 4: Transfer Size Violation (Bug 2)**  
- Provide an `ar_size_in` value **greater than `NATURAL_SIZE`** when `SUPPORTS_NARROW_BURST=1`.  
- Expect the checker to raise a **size violation error**.  

### **Scenario 5: AXI3 Length Restriction Violation**  
- Set `ar_len_in` with **top 4 bits nonzero** when `ENABLE_AXI3 = 1`.  
- Expect the checker to flag a **burst length violation**.  

---

## **Checker Functionality**  

The range checker must:  
- Validate **address, ID, size, and burst length** constraints.  
- Detect **invalid upper bits** in `ar_addr_out`, `ar_id_out`, and `ar_len_out`.  
- Enforce **transfer size rules** based on `SUPPORTS_NARROW_BURST`.  
- Generate **error messages (`$error`)** if any protocol violations occur.  

The following checkers must be implemented:

1. **Check `ar_addr_out` for Out-of-Range Bits**  
   - Bits **above `LOGICAL_ADDRESS_WIDTH` in `ar_addr_out`** must be zero.  
   - If any higher bit is set, flag an error.  

2. **Check `ar_id_out` for Out-of-Range Bits**  
   - Bits **above `LOGICAL_ID_WIDTH` in `ar_id_out`** must be zero.  
   - If any higher bit is set, an error will be raised.  

3. **Validate `ar_size_out` Against `NATURAL_SIZE`**  
   - If `SUPPORTS_NARROW_BURST = 1`, `ar_size_out` **must be ≤ NATURAL_SIZE**.  
   - If `SUPPORTS_NARROW_BURST = 0`, `ar_size_out` **must be exactly equal to NATURAL_SIZE**.  
   - Any violation should raise an error.  

4. **Enforce AXI3 Burst Length Constraints**  
   - If `ENABLE_AXI3 = 1`, **top 4 bits of `ar_len_out` must be zero**.  
   - Any non-zero bit in `ar_len_out[7:4]` should trigger an error.  

---

Develop a **testbench** that:  
- Generates **stimulus** to drive valid and invalid AXI Read transactions.  
- Implements **checkers** to verify DUT compliance with AXI protocol constraints.  
- Reports **violations via `$error` messages** for incorrect address, ID, size, and burst length settings.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
