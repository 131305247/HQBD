Modify the given SystemVerilog testbench to include checkers to validate the output of a **synchronous Muller C-element** module `sync_muller_c_element`, which processes input signals through a configurable pipeline and produces a single-bit output based on the state of the inputs in the final pipeline stage. The **stimulus is provided**, and the modified testbench should add the logic to verify that the **DUT (Design Under Test)** correctly computes the output according to the expected behavior.

---

## **Design Details**

### **1. Parameterization**
1. **NUM_INPUT**: Specifies the number of input signals.
   - Default: `5`
2. **PIPE_DEPTH**: Defines the number of pipeline stages.
   - Default: `4`

### **2. Functional Behavior**
1. **Pipeline Operation**:
   - The pipeline captures and shifts the input states through `PIPE_DEPTH` stages.
   - Inputs propagate stage by stage until they reach the final stage.
   - **Latency:** The output reflects the processed state of the inputs **after `PIPE_DEPTH + 1` clock cycles**.
2. **Output Logic**:
   - The output signal is set high (`1`) if all inputs in the last pipeline stage are high.
   - The output signal is set low (`0`) if all inputs in the last pipeline stage are low.
   - Otherwise, the output maintains its previous state.
3. **Control Signal Behavior**:
   - **Reset (`srst`)**: Active-high synchronous reset that clears the pipeline and output.
   - **Clear (`clr`)**: Active high signal, clears the pipeline and output without resetting.
   - **Clock Enable (`clk_en`)**: Active high signal, controls whether the pipeline registers update on the rising edge of the clock.

### **Inputs and Outputs**
- **Inputs**:
  - `clk`: Clock signal.
  - `srst`: Synchronous reset signal (active high).
  - `clr`: Clear signal.
  - `clk_en`: Clock enable signal.
  - `inp[NUM_INPUT-1:0]`: NUM_INPUT-width vector representing the input signals.
- **Outputs**:
  - `out`: Output signal based on the logical state of the inputs in the last pipeline stage.

---

## **Testbench Requirements**

### **1. Instantiation**
- `sync_muller_c_element` is already instantiated as `sync_muller_c_element_inst`, with all input and output signals connected.

### **2. Clock Generation**
- Testbench generates a **500 MHz clock** to synchronize the DUT.
- The **clock period is 2 ns**, meaning the signal toggles **every 1 ns**.

### **3. Testbench Components**

#### **Parameters**
- `NUM_INPUT`: Number of Inputs
- `PIPE_DEPTH`: Number of Pipeline stages.

#### **Signals**
- `clk`: Clock signal.  
- `srst`: Synchronous reset.  
- `clr`: Clear signal.  
- `clk_en`: Clock enable signal.  
- `[NUM_INPUT-1:0] inp`: Input vector.  
- `out`: DUT output.  
- `out_expected`: Expected output for verification.  
- `[NUM_INPUT-1:0] in_queue`: **Queue** to store input values applied to the DUT.  
- `out_matched`: Indicates whether `out` matches `out_expected`.  

### **4. Design Under Test (DUT)**
- The **stimulus is provided**, which applies test patterns to the DUT.  
- The testbench should focus on enhancing this by **writing a checker** that verifies correctness.

---

## **5. Use of Queues in Verification**
- **Queues enable continuous input driving** without waiting for previous results.  
- **How it works**:
  1. Every new input applied to the DUT is **pushed** into `in_queue`.  
  2. When the expected output appears **after `PIPE_DEPTH + 1` cycles**, the **corresponding input is popped** from `in_queue`.  
  3. The **expected output (`out_expected`) is generated** from the popped input.  
  4. The **actual DUT output (`out`) is compared** with `out_expected`.  
  5. If mismatched, `$error` is raised.  

---

## **6. Test Procedure**

### **Test Cases to be Verified**
The checker must validate the **following test cases**:

#### **1. Reset Behavior**
- Given stimulus applies `srst = 1` for multiple cycles. Add checker logic to verify that:
  - The output (`out`) is cleared to `0`.

#### **2. Normal Operation**
- Apply a sequence of random `inp` values.
- Ensure that the **output updates after `PIPE_DEPTH + 1` cycles**.
- Verify that:
  - `out = 1` when **all inputs in the final pipeline stage are `1`**.
  - `out = 0` when **all inputs in the final pipeline stage are `0`**.
  - `out` holds its **previous value** when inputs are mixed.

#### **3. Clock Enable Behavior**
- Hold `clk_en = 0` while applying inputs.
- Verify that the pipeline **does not update** and `out` remains unchanged.
- Set `clk_en = 1` and check if **pipeline processing resumes**.

#### **4. Clear Signal (`clr`) Behavior**
- Set `clr = 1` mid-operation and ensure that:
  - The output are cleared.
  - Normal operation resumes after `clr` is de-asserted.

---

### **7. Checker Functionality**
- Implement a **checker logic** that:
  - Computes the **expected output** using a reference model based on the **Muller C-element logic**.
  - **Accounts for the pipeline delay (`PIPE_DEPTH + 1` cycles)** when determining expected results.
  - Compares the **DUT output (`out`)** against the expected result (`out_expected`).
  - Reports errors using `$error` when mismatches occur.

### **8. Simulation Control**
- Use `$display` statements to log test case execution.
- Print **"All tests passed."** if all cases pass; otherwise, report errors and stop the simulation.

---

## **Expected Deliverables**
- Modified testbench with **SystemVerilog checker** that verifies the `sync_muller_c_element` module's output against expected results.

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
