Develop a **SystemVerilog testbench checker** to validate the **AXI Stream protocol compliance** of the **`axi_stream_basic`** module. The testbench must serve as a **protocol checker**, ensuring that the DUT correctly follows **AXI-Stream handshake rules** and maintains data integrity across different scenarios. The testbench must generate **input transactions** covering all AXI-Stream handshake conditions and implement checker logic to verify the DUT’s correctness based on expected behavior.

---

## **Design Details**  

### **1. Functional Behavior**  

The **AXI-Stream** interface follows a **valid-ready handshake** protocol to facilitate data transfer between components. The DUT **`axi_stream_basic`** processes input signals and passes them through to its outputs while ensuring protocol integrity.

#### **1.1 Parameters**  
- `DATA_WIDTH` = 8 → Defines the width of the data signal.  
- `ID_WIDTH` = 4 → Specifies the width of the ID field.  
- `USER_WIDTH` = 2 → Specifies the width of the user signal.  

#### **1.2 Input Ports**  
- `clk`: Clock signal controlling data transfer.  
- `ready_in`: Indicates that the receiver is ready to accept data.  
- `valid_in`: Indicates that the sender has valid data.  
- `last_in`: Indicates the last transfer in a transaction.  
- `data_in`: Input data bus.  
- `strobe_in`: Strobe signal indicating valid bytes.  
- `id_in`: Transaction ID field.  
- `user_in`: User-defined sideband signal.  

#### **1.3 Output Ports**  
- `ready_out`: Ready signal propagated from input.  
- `valid_out`: Valid signal propagated from input.  
- `last_out`: Last signal propagated from input.  
- `data_out`: Data output bus.  
- `strobe_out`: Strobe output bus.  
- `id_out`: ID field output.  
- `user_out`: User signal output.  

---

## **Testbench Structure**  

### **1. Clock Generation**  
- Generate a **100 MHz clock** (`clk`) by toggling it **every 5 ns** (`CLK_PERIOD/2 = 5 ns`).  

### **2. Reset Sequencing**  
- Ensure **proper reset behavior** before initiating test sequences.  

### **3. AXI Stream Stimulus Generation**  
- Generate **valid and invalid** AXI Stream transactions for verification.  

### **4. Checker Implementation**  
- Implement assertion-based checkers to verify:  
  - **Stable Data When No Handshake (`valid_out=1` & `ready_out=0`)**  
  - **Valid Signal Stability (`valid_out` should not drop unless `ready_out=1`)**  
  - **Correct Transmission of `last_out`**  
  - **Ensuring No Undefined (`X` or `Z`) Values in Handshake Signals**  
  - **Ensuring `data_out`, `strobe_out`, `id_out`, and `user_out` Stay Constant Without Handshake**  

---

## **Test Scenarios**  

### **Scenario 1: Normal Handshake**  
- `valid_in` asserted, `ready_in` asserted.  
- Expect proper data transmission (`data_out = data_in`).  

### **Scenario 2: Valid Held High Without Handshake**  
- `valid_in` remains high, `ready_in` deasserted.  
- `valid_out` remains high, and `data_out` remains unchanged.  

### **Scenario 3: Data Must Not Change Without Handshake**  
- `valid_in` remains high, `ready_in` deasserted.  
- `data_out`, `strobe_out`, `id_out`, and `user_out` remain unchanged.  

### **Scenario 4: No Spurious `valid_out` Drops**  
- Ensure `valid_out` does not fall unless `ready_out` was asserted.  

---

## **Checker Functionality**  

The protocol checker must:  
- Monitor **valid-ready handshake** rules.  
- Detect **unexpected transitions** in `valid_out` and `ready_out`.  
- Ensure **data consistency** during handshake delays.  
- Generate **error messages (`$error`)** if any protocol violations occur.  

The following checkers must be implemented:

1. **Check `valid_out` and `ready_out` for Undefined Values (`X` or `Z`)**  
   - The `valid_out` and `ready_out` signals should **never be undefined (`X` or `Z`)**.  
   - If either signal is in an **invalid state**, the testbench must trigger an **error message (`$error`)**.  

2. **Ensure `valid_out` Does Not Fall Without a Handshake**  
   - `valid_out` should **not transition from `1 → 0` unless `ready_out` was `1` in the previous cycle**.  
   - If `valid_out` falls while `ready_out` was `0`, the testbench must flag an error.  

3. **Ensure `last_out` Does Not Change Without a Handshake**  
   - The **last transaction signal (`last_out`) must remain stable** if `valid_out` is high but `ready_out` is low.  
   - If `last_out` changes without a handshake, the testbench should trigger an error.  

4. **Ensure `strobe_out` Remains Stable Without a Handshake**  
   - `strobe_out` must **not change** if `valid_out` remains high while `ready_out` is low.  
   - If a handshake occurs (`valid_out` and `ready_out` both high), `strobe_out` should be valid and **not contain `X` or `Z` values**.  

5. **Ensure `data_out`, `id_out`, and `user_out` Remain Stable Without a Handshake**  
   - If `valid_out=1` and `ready_out=0`, all these signals must **retain their previous values**.  
   - Any unexpected change must trigger an **error (`$error`)**.  

---

Develop a **testbench** that:  
- Generates **stimulus** to drive valid and invalid AXI Stream transactions.  
- Implements **checkers** to verify DUT compliance with AXI-Stream protocol constraints.  
- Reports **violations via `$error` messages** for incorrect valid-ready handshakes, unexpected drops, and unstable signals.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
