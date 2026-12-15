Elaborate on assertion properties to ensure that the `CTRL_UPDATE` state of the `prince_core` module's FSM is safe. The properties should check the following:

1. The `CTRL_UPDATE` state must be reachable from a valid previous state when the design is ready and a new computation starts, assuming the necessary clock cycles have elapsed.
2. After reaching the `CTRL_UPDATE` state, the design must be ready for a new computation in the next cycle.
3. The design must transition to a new state in the cycle following its entry into the `CTRL_UPDATE` state.

The following requirements must be addressed:
- The properties must be placed in a separate module named `prince_core_update_state_safety_check`, which instantiates `prince_core` as the DUT (Device Under Test) for verification.
- The properties must directly reference internal DUT signals to perform verification.

---

### **Design Specification: `prince_core`**

#### **Inputs:**  
- **clk**: System clock (rising edge).  
- **reset_n**: Active-low asynchronous reset.  
- **encdec**: Mode selection (1 = encryption, 0 = decryption).  
- **next**: Starts encryption/decryption when asserted.  
- **key** (`[127:0]`): 128-bit encryption key.  
- **block** (`[63:0]`): 64-bit input (plaintext or ciphertext).  

#### **Outputs:**  
- **ready**: High when the core is idle and ready for a new operation.  
- **result** (`[63:0]`): 64-bit processed output (ciphertext or plaintext).  

---

### **Functional Overview:**  
- Implements **PRINCE**, a lightweight 64-bit block cipher with a **128-bit key**.  
- Uses a **12-round transformation**, split into forward and inverse rounds for encryption and decryption.  
- Computes the result over multiple clock cycles, updating internal registers.  
- The **FSM state** is controlled by:  
  - `core_ctrl_reg`: Holds the current state.  
  - `core_ctrl_new`: Stores the next state before updating.  

---

### **FSM (Finite State Machine) States:**  
1. **CTRL_IDLE**: Waits for `next` to start processing. (`ready = 1`)  
2. **CTRL_PIPE0 → CTRL_PIPE1 → CTRL_PIPE2**: Sequential processing stages applying encryption/decryption transformations.  
3. **CTRL_UPDATE**: Writes the final result, sets `ready = 1`, and returns to `CTRL_IDLE`.  

`core_ctrl_reg` updates to `core_ctrl_new` on each clock cycle when a transition occurs.  

---

### **Signal Behavior:**  

| **Signal**   | **Description**                               |
|--------------|-----------------------------------------------|
| **clk**      | Drives all internal operations.               |
| **reset_n**  | Resets internal registers.                    |
| **next**     | Triggers processing when asserted.            |
| **encdec**   | Selects encryption (`1`) or decryption (`0`). |
| **key**      | 128-bit secret key.                           |
| **block**    | Input data (plaintext/ciphertext).            |
| **ready**    | High when idle, low during processing.        |
| **result**   | Outputs the processed 64-bit data.            |

---

### **Processing Flow:**  
1. **Idle:** `ready = 1`, waits for `next`.  
2. **Pipeline Processing:** Transitions through `PIPE0 → PIPE1 → PIPE2`.  
3. **Update:** Stores result, sets `ready = 1`, returns to `CTRL_IDLE`.  

**Key Features:**  
- **Low-latency:** Optimized for fast encryption/decryption.  
- **Encryption & Decryption Support:** Controlled via `encdec`.  
- **FSM Control:** `core_ctrl_reg` determines state transitions.  
- **Internal Key Schedule:** Uses `k0`, `k1`, and derived `kp` for transformations.  

---

### **Note:**  
- An **assertion failure** must include a **descriptive error message** to aid debugging.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
