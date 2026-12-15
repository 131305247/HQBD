Modify the given SystemVerilog testbench to implement a **checker** to validate the output of a `moving_average` module, which computes a sliding window average over incoming **12-bit unsigned data**. The **stimulus is already provided**, and the task is to add a checker that verifies that the **DUT (Design Under Test)** correctly computes the moving average over the last 8 input samples.

---

## **Design Details**

### **1. Functional Behavior**
1. **Moving Average Computation**:  
   - The module continuously receives **12-bit input samples** (`data_in`) and maintains a **sliding window** of the last **8 samples** stored in an internal memory.  
   - The output (`data_out`) is computed as:  
     ```text
     data_out = (sum of last 8 samples) / 8
     ```
   - On each clock cycle, a new `data_in` value is stored in memory while the oldest value is read and removed from the sum.

2. **Continuous Input Processing**:  
   - The design supports **continuous data input** without waiting for prior computations to complete.  
   - New values can be provided **every cycle** when `enable` is high.  

3. **Latency**:  
   - The output reflects a **valid moving average calculation** after **8 valid input samples**.  
   - If fewer than 8 samples have been received after reset, the output is the sum of available samples divided by 8.  
   - **`data_out` updates on the clock cycle immediately following `data_in`, meaning it reflects the moving average of all input samples received up to the previous cycle.**  

4. **Reset Behavior**:  
   - When `reset` is asserted (active high), the output is cleared to `0`, and the internal buffer is also reset.  
   - After reset is de-asserted, the moving average calculation starts fresh.  

---

## **2. Inputs and Outputs**

### **Inputs**
- `clk`: Clock signal (positive edge-triggered).  
- `reset`: Active-high synchronous reset.  
- `enable`: Active-high signal that enables data processing.  
- `data_in`: 12-bit input data sample.  

### **Outputs**
- `data_out`: 12-bit computed moving average output.  

---

## **3. Testbench Requirements**

### **1. Instantiation**
- The design `moving_average` is instantiated as `moving_average_inst`, with all input and output signals connected.

### **2. Clock Generation**
- The DUT operates with a **500 MHz clock** (2 ns period). The testbench should ensure proper synchronization with this clock.

### **3. Testbench Components**

#### **Signals**
- `clk`: Clock signal.  
- `reset`: Active-high synchronous reset.  
- `enable`: Active-high signal that enables data processing.  
- `enable_reg`: Registered version of `enable`, used for verification.  
- `data_in`: 12-bit input data sample.  
- `data_out`: 12-bit DUT output (computed moving average).  
- `exp_data_out`: Expected output computed from stored input samples.  
- `start_test`: Signal indicating the start of input generation.  
- `start_test_reg`: Registered version of `start_test`, used for controlling stimulus.  
- `accum_data_in`: **Buffer storing the last 8 samples** for computing the expected moving average.  

---

## **4. Use of Buffer in Verification and Checker Functionality**
- **The testbench maintains a buffer (`accum_data_in`) to store the last 8 samples for computing the expected output.**  
- The verification process works as follows:  
  1. **When `enable` is asserted, shift `data_in` into `accum_data_in`**, storing the last 8 samples.  
  2. **Compute `exp_data_out` as the sum of all values in `accum_data_in`, divided by 8.**  
  3. **Compare `exp_data_out` with `data_out` from the DUT.**  The checker should continuously verify each computation cycle and ensure that new inputs can be provided without blocking.  
  4. **If a mismatch occurs, log an error using `$error`.**  
  5. **Continue monitoring until all expected computations have been verified.**   

---

## **6. Simulation Control**
- Use `$display` statements to log test case execution.  
- Print a message if all cases pass. Otherwise, report errors and stop the simulation.  

---

## **Expected Deliverables**
- **SystemVerilog checker** that uses the existing stimulus and verifies the `moving_average` module’s output against expected results using the new checker logic. 

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
