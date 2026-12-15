Modify `load_store_unit` module to add a new input signal to control whether the data should be **sign-extended** or **zero-extended** when loaded into the writeback stage. This input will dictate how smaller-than-word data types (halfword or byte) are handled during the load operation.

#### **New Input Signal**
| **Signal**              | **Direction** | **Width** | **Description**                                                                                          |
|-------------------------|---------------|-----------|----------------------------------------------------------------------------------------------------------|
| `ex_if_extend_mode_i`   | Input         | 1-bit     | Specifies the extension mode for halfword and byte loads: `0` for zero-extension, `1` for sign-extension.|


---

#### **Functional Behavior**
1. **For Halfword (`ex_if_type_i = 0x1`) and Byte (`ex_if_type_i = 0x0`) Load Operations:**
   - If `ex_if_extend_mode_i = 0` (Zero-Extend):
     - The loaded byte or halfword is shifted to the least significant bits and padded with zeros in the upper bits of the register.
   - If `ex_if_extend_mode_i = 1` (Sign-Extend):
     - The loaded byte or halfword is shifted to the least significant bits and sign-extended by replicating the most significant bit (MSB) of the data into the upper bits.

2. **For Word (`ex_if_type_i = 0x2`) Load Operations:**
   - The new input has **no effect**, as word loads already utilize the full 32-bit width.

---

#### **Writeback Stage Behavior**
- During load transactions, the load/store unit will apply the specified extension mode before updating `wb_if_rdata_o` with the read data.
- The extended data will be presented to the writeback stage as:
  - **Zero-Extended:** The upper bits are filled with `0`s.
  - **Sign-Extended:** The upper bits replicate the MSB of the loaded data.

---

#### **Example Scenarios**
| **Load Type**  | **Read Data (`dmem_rsp_rdata_i`)** | **Extend Mode (`ex_if_extend_mode_i`)** | **Byte Enable (`dmem_be`)** | **Result (`wb_if_rdata_o`)** |
|----------------|------------------------------------|-----------------------------------------|-----------------------------|------------------------------|
| Byte Load      | `0x00000080`                       | `0` (Zero-Extend)                       | `0x1`                       | `0x00000080`                 |
| Byte Load      | `0x00000080`                       | `1` (Sign-Extend)                       | `0x1`                       | `0xFFFFFF80`                 |
| Halfword Load  | `0x00008000`                       | `0` (Zero-Extend)                       | `0x3`                       | `0x00008000`                 |
| Halfword Load  | `0x00008000`                       | `1` (Sign-Extend)                       | `0x3`                       | `0xFFFF8000`                 |
| Word Load      | `0x12345678`                       | N/A                                     | `0xF`                       | `0x12345678`                 |
| Byte Load      | `0xDE000000`                       | `0` (Zero-Extend)                       | `0x8`                       | `0x000000DE`                 |
| Byte Load      | `0xDE000000`                       | `1` (Sign-Extend)                       | `0x8`                       | `0xFFFFFFDE`                 |

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
