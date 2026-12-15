Add **SystemVerilog Assertions (SVA)** to validate the behavior of the `load_store_unit ` module. 

## **RTL Design Overview**  

#### **Description:**
The `load_store_unit` (LSU) handles memory read and write operations, managing both aligned and misaligned accesses. It interfaces with the execution stage, writeback stage, and memory subsystem, ensuring that correct addresses, byte enables, and data are sent for load/store operations. It also manages the timing for data propagation between stages and ensures memory access validity using assertions.

---

#### **Ports:**

##### **Inputs:**
- **clk**: Clock signal for synchronization.
- **rst_n**: Active-low reset signal.
- **ex_if_req_i**: LSU request signal indicating a memory access request.
- **ex_if_we_i**: Write enable signal (0 for load, 1 for store).
- **ex_if_type_i**: Data type (byte, halfword, or word).
- **ex_if_wdata_i**: Data to be written (for store operations).
- **ex_if_addr_base_i**: Base address for the load/store operation.
- **ex_if_addr_offset_i**: Offset to be added to the base address for memory access.
- **ex_if_extend_mode_i**: Sign-extension or zero-extension mode for loads.

##### **Outputs:**
- **ex_if_ready_o**: Ready signal indicating LSU is ready for a new request.
- **wb_if_rdata_o**: Data read from memory (for load operations).
- **wb_if_rvalid_o**: Valid signal for the read data.
- **dmem_req_o**: Memory request signal to DMEM.
- **dmem_gnt_i**: Grant signal from DMEM, indicating the request has been accepted.
- **dmem_req_addr_o**: Address for memory access.
- **dmem_req_we_o**: Write enable signal to DMEM.
- **dmem_req_be_o**: Byte enable signal for the memory access.
- **dmem_req_wdata_o**: Data to be written to DMEM (for store operations).
- **dmem_rsp_rdata_i**: Data read from DMEM (for load operations).
- **dmem_rvalid_i**: Valid signal for the data read from DMEM.

---

#### **Internal Signals:**
- **state**: Current state of the load/store unit, which can be IDLE, ALIGNED, or MISALIGNED states.
- **next_state**: Next state to transition to based on the current state and input conditions.
- **two_transactions**: Flag indicating whether the current operation requires two transactions (misaligned access).
- **addr_0, addr_1**: Addresses for the two memory transactions in case of misalignment.
- **be_0, be_1**: Byte enable signals for the two transactions in case of misalignment.
- **wdata_q**: Data to be written to memory.
- **data_rdata_ext**: Extended read data based on the data type.
- **wb_rsp_valid**: Validity of the response data for writeback.

---

#### **Module Behavior:**

1. **Address and Byte Enable Calculation:**
   - The LSU calculates memory addresses and byte enables depending on the data type (byte, halfword, word). 
   - If the address is misaligned, the operation is split into two transactions (requiring `two_transactions`).

2. **State Machine:**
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


3. **Request Handling:**
   - The LSU monitors the `ex_if_req_i` signal to trigger a memory request.
   - It determines whether the request is aligned or misaligned based on `two_transactions` and prepares the corresponding memory access signals.

4. **Memory Request Generation:**
   - Based on the request, the LSU asserts `dmem_req_o` and provides the memory address, byte enables, and data to the memory subsystem.
   
5. **Response Handling:**
   - For load operations, data is read from memory (`dmem_rsp_rdata_i`), extended according to the data type, and sent to the writeback stage (`wb_if_rdata_o`).
   - The module ensures proper timing and validity by controlling `dmem_req_o` and `dmem_rsp_rdata_i` based on the state transitions.

---
## Assertion Details

### 1. **Invalid State Assertion**
Write an assertion to check that the `state` signal is always inside a valid set of states. The valid states include:
- `IDLE`
- `MISALIGNED_WR`, `MISALIGNED_WR_1`
- `MISALIGNED_RD`, `MISALIGNED_RD_GNT`, `MISALIGNED_RD_GNT_1`, `MISALIGNED_RD_1`
- `ALIGNED_RD_GNT`, `ALIGNED_RD`, `ALIGNED_WR`, `ALIGNED_WB`
- `MISALIGNED_WB`

---

### 2. **Request When Not Ready Assertion**
Write an assertion to ensure that if `ex_if_req_i` is active only if `ex_if_ready_o` also active. This asserts that a request cannot happen if the system isn't ready.

---

### 3. **Aligned Write Assertion**
Write an assertion to check that when an aligned write request is directed to the memory, the memory responds with a grant (dmem_gnt_i) within 1 to 6 cycles.

---

### 4. **Aligned Read Assertion**
Write an assertion to check that when an aligned read request is directed to the memory, the memory responds with a grant (dmem_gnt_i) within 1 to 6 cycles, followed by the memory returning the data (dmem_rvalid_i) within the next 1 to 6 cycles.

---

### 5. **Misaligned Read Assertion**
Write an assertion to check that when a **misaligned read** request is directed, `dmem_req_o` is asserted twice to the memory. The memory should respond with a grant (`dmem_gnt_i`) within 1 to 6 cycles, followed by returning the data (`dmem_rvalid_i`) within the next 1 to 6 cycles. The sequence should occur as follows:

1. `dmem_req_o` is asserted to initiate the first transaction.
2. Once the memory grants the request, within 1 to 6 cycles, `dmem_req_o` is deasserted, and the module waits for `dmem_rvalid_i` to be asserted within 1 to 6 cycles before initiating the second transaction.
3. `dmem_req_o` is asserted again to initiate the second transaction.
4. When the memory grants the request, within 1 to 6 cycles, `dmem_req_o` is deasserted, and the module waits for `dmem_rvalid_i` to be asserted within 1 to 6 cycles, completing the misaligned read operation.

---

### 6. **Misaligned Write Assertion**
Write an assertion to check that when a **misaligned write** request is directed, `dmem_req_o` is asserted once to the memory. The memory should respond with a grant (`dmem_gnt_i`) within 1 to 6 cycles, followed by another grant (`dmem_gnt_i`) within the next 1 to 6 cycles. The sequence should occur as follows:

1. `dmem_req_o` is asserted to initiate the first transaction.
2. Once the memory grants the request, within 1 to 6 cycles, `dmem_req_o` **remains high**, and the module initiates the second transaction (without deasserting `dmem_req_o` in between).
3. When the memory grants the second request, within 1 to 6 cycles, `dmem_req_o` is deasserted, completing the misaligned write operation.
 
## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the incorrect behavior.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
