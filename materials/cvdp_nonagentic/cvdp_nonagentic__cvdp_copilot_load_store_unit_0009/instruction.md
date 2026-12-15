Modify the `load_store_unit` module to support handling of **address-misaligned accesses**. For load and store operations where the effective address is not naturally aligned to the referenced data type (e.g., aligned to a four-byte boundary for word accesses or a two-byte boundary for halfword accesses), the operation should be performed as **two separate bus transactions** if the data item crosses a word boundary.

### **Requirements**
1. **Scenarios Requiring Two Transactions:**
   - **Word Access (Load/Store):** If the address is not aligned to a four-byte boundary (e.g., `data_addr_int[1:0] != 2'b00`).
   - **Halfword Access (Load/Store):** If the address crosses a word boundary (e.g., `data_addr_int[1:0] == 2'b11`).

2. **Order of Transactions:**
   - For misaligned accesses, the transaction corresponding to the **lower address** must be performed first.
   - The second transaction completes the load or store operation for the remaining part of the data.


3. **Finite State Machine (FSM):**
   - Use an FSM to manage all cases, including aligned and misaligned accesses. Each bus transaction is controlled by the FSM, which determines whether to issue another transaction based on alignment and grant/valid signals from the data memory. The load/store unit must adhere to the existing data cache interface protocol, ensuring that all interactions with the memory subsystem remain compatible. The `load_store_unit` module must ensure that all data cache bus signals are zeroed whenever `dmem_req_o` is deasserted. 

4. **Data Handling:**
   - For misaligned load operations, the Writeback stage receives the raw data directly from the data memory response (dmem_rsp_rdata_i) per transaction.
   - For store operations, It's assumed that the input write data is correctly pre-aligned to match the memory's address boundaries. For example, if the write data is 0xAABBCCDD:
     - Byte 0xAA will be stored at word offset 0x3.
     - Byte 0xBB will be stored at word offset 0x2.
     - Byte 0xCC will be stored at word offset 0x1.
     - Byte 0xDD will be stored at word offset 0x0.
---

### **FSM Description**

Below is the FSM representation to handle all scenarios:

```mermaid
stateDiagram-v2
    direction LR
    [*] --> IDLE: rst_n
    IDLE --> MISALIGNED_WR: wr and misaligned
    MISALIGNED_WR --> MISALIGNED_WR_1: granted
    MISALIGNED_WR_1 --> IDLE: granted
    IDLE --> MISALIGNED_RD: rd and misaligned
    MISALIGNED_RD --> MISALIGNED_RD_GNT: granted
    MISALIGNED_RD_GNT --> MISALIGNED_RD_1: dmem_rvalid_i
    MISALIGNED_RD_1 --> MISALIGNED_RD_GNT_1: granted
    MISALIGNED_RD_GNT_1 --> IDLE: dmem_rvalid_i
    IDLE --> ALIGNED_WR: wr and aligned
    ALIGNED_WR --> IDLE: granted
    IDLE --> ALIGNED_RD: rd and aligned
    ALIGNED_RD --> ALIGNED_RD_GNT: granted
    ALIGNED_RD_GNT --> IDLE: dmem_rvalid_i
```

### **FSM State Descriptions**
1. **IDLE:**
   - Default state where the LSU waits for a request from the execute stage.
   - Transitions to either `ALIGNED_WR`, `ALIGNED_RD`, `MISALIGNED_WR`, or `MISALIGNED_RD` based on the type and alignment of the request.

2. **ALIGNED_WR:**
   - Handles single bus transaction for an aligned store.
   - Transitions back to `IDLE` after the grant signal.

3. **ALIGNED_RD:**
   - Handles single bus transaction for an aligned load.
   - Transitions back to `IDLE` after the data memory response (`dmem_rvalid_i`).

4. **MISALIGNED_WR:**
   - Initiates the first bus transaction for a misaligned store.
   - Transitions to `MISALIGNED_WR_1` after the first grant signal.

5. **MISALIGNED_WR_1:**
   - Completes the second bus transaction for a misaligned store.
   - Returns to `IDLE` after the second grant signal.

6. **MISALIGNED_RD:**
   - Initiates the first bus transaction for a misaligned load.
   - Transitions to `MISALIGNED_RD_GNT` after the first grant signal.

7. **MISALIGNED_RD_GNT:**
   - Waits for the first data response (`dmem_rvalid_i`) and transitions to `MISALIGNED_RD_1`.

8. **MISALIGNED_RD_1:**
   - Initiates the second bus transaction for a misaligned load.
   - Transitions to `MISALIGNED_RD_GNT_1` after the second grant signal.

9. **MISALIGNED_RD_GNT_1:**
   - Waits for the second data response (`dmem_rvalid_i`) and transitions back to `IDLE`.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
