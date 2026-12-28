Elaborate assertion properties to ensure that the `CTRL_IDLE` state of the `sha1_core` module's FSM is safe. The properties should verify the following conditions:

1. The design **must** enter the `CTRL_IDLE` state immediately after an asynchronous reset.  
2. The `CTRL_IDLE` state **must** indicate that the design is ready to process new data.  
3. The design **must** return to the `CTRL_IDLE` state after completing a computation.  

It is necessary to address the requirements described below.

- The properties should be placed in a separate module named `sha1_core_rounds_safety_check` that instantiates `sha1_core` as a DUT (Device Under Test).  
- The properties should directly reference internal DUT signals to perform verification.  

## **Design Specifications**  

### **Module Name:** `sha1_core`  

### **Inputs:**  
- **clk**: System clock (rising edge).  
- **reset_n**: Active-low asynchronous reset.  
- **init**: Signal to start hashing with a new block.  
- **next**: Signal to continue hashing with a new block after initialization.  
- **block** (`[511:0]`): 512-bit input data block.  

### **Outputs:**  
- **ready**: Indicates when the core is ready to process a new block.  
- **digest** (`[159:0]`): The 160-bit computed hash value.  
- **digest_valid**: Indicates that the digest output is valid.  

### **Functional Overview:**  
- When **init** is asserted, the core initializes the hash state using SHA-1 constants and begins processing the input block.  
- When **next** is asserted, the core continues processing with the new block.  
- The FSM transitions through:  
  - **CTRL_IDLE**: Waiting for `init` or `next`.  
  - **CTRL_ROUNDS**: Processing 80 rounds of SHA-1.  
  - **CTRL_DONE**: Finalizing the hash and updating the digest.  
- When processing is complete, **digest_valid** is asserted, and **ready** becomes high.  
- The core uses a **W memory scheduler** (`sha1_w_mem` module) to expand the input block into 80 words dynamically.  

Internally, the FSM state transitions are controlled by the `sha1_ctrl_reg` register, which holds the current state, and `sha1_ctrl_new`, which represents the next state. The `sha1_ctrl_we` signal determines when the state register updates. These registers ensure that the core progresses through the expected SHA-1 processing stages and returns to `CTRL_IDLE` upon completion.  

There is a threshold (`SHA1_ROUNDS`) for the number of cycles in the `CTRL_ROUNDS` state, and an internal counter named `round_ctr_reg` is used to control the rounds, limited to the threshold.

### **Note:**  
- An **assertion failure** must include a **descriptive error message** to aid debugging

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
