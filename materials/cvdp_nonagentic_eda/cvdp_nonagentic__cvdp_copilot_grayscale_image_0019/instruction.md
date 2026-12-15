Modify the SystemVerilog testbench **`tb_conv3x3`** to include a checker that verifies the correctness of the **`conv3x3`** module. The testbench already comprises stimulus generator to execute multiple test cases of 3x3 convolution. Enhance the testbench by including checker by comparing `convolved_data` against a reference model, flagging mismatches using `$display` and `$error`. Ensure the functionality validation with edge cases (uniform images, single-pixel influence, weighted kernels, reset behavior) and randomized testing for robustness.

---

## Design Specification

- The module **accepts 8-bit pixel values** and **8-bit kernel weights** as inputs and produces a **16-bit convolved output** to accommodate larger sum values.  
- **Element-wise multiplication** is performed between the image pixels and kernel weights, ensuring accurate convolution computation.  
- The computed sum is **normalized by dividing by 9**, ensuring proper averaging in the convolution process.  
- The module is designed for pipelined operation, where computations occur in a combinational block, and the final output is registered on the clock edge.  
- A proper **reset mechanism initializes the output to zero**, ensuring a known starting state when `rst_n` is asserted low.  

---

### **Interfaces**

#### **Input Signals**  

- **`clk`**: Design work based on posedege of clockSystem clock.  
- **`rst_n`**: Active-low **asynchronous reset**.  
- **`image_data0`** to **`image_data8`** (**8-bit each**): Represents a **3x3 image patch**, where:  
  - `image_data0 [7:0]` → Top-left pixel  
  - `image_data1 [7:0]` → Top-middle pixel  
  - `image_data2 [7:0]` → Top-right pixel  
  - `image_data3 [7:0]` → Middle-left pixel  
  - `image_data4 [7:0]` → Center pixel  
  - `image_data5 [7:0]` → Middle-right pixel  
  - `image_data6 [7:0]` → Bottom-left pixel  
  - `image_data7 [7:0]` → Bottom-middle pixel  
  - `image_data8 [7:0]` → Bottom-right pixel  

- **`kernel0`** to **`kernel8`** (**8-bit each**): Represents the **3x3 convolution kernel**, applied to the image patch in the same order. 
  
#### **Kernel Signals **  

- **`kernel0 [7:0]`** → Weight for the **top-left** pixel  
- **`kernel1 [7:0]`** → Weight for the **top-middle** pixel  
- **`kernel2 [7:0]`** → Weight for the **top-right** pixel  
- **`kernel3 [7:0]`** → Weight for the **middle-left** pixel  
- **`kernel4 [7:0]`** → Weight for the **center** pixel  
- **`kernel5 [7:0]`** → Weight for the **middle-right** pixel  
- **`kernel6 [7:0]`** → Weight for the **bottom-left** pixel  
- **`kernel7 [7:0]`** → Weight for the **bottom-middle** pixel  
- **`kernel8 [7:0]`** → Weight for the **bottom-right** pixel  

Each kernel value corresponds to a specific position in the 3x3 convolution operation and determines the weighted sum of the respective image pixels.  

#### **Output Signals**  

- **`convolved_data [15:0]`**: 16-bit output representing the **convolution result** after applying the kernel to the image patch.  


---

## **Testbench checker  Specification**
The `conv3x3` module processes the convolution using **matrix multiplication**, where:
[text{convolved\_data} = \sum_{i=0}^{8} (\text{image\_data}[i] \times \text{kernel}[i]) \div 9]


### 1. 3x3 Convolution Operation
The module performs a **3x3 convolution** by multiplying each input pixel value with a corresponding kernel weight and summing the results.

### 2. Summation and Normalization
The computed **sum of the products** is divided by **9** to normalize the result before outputting it.

### 3. Clocked Output Registering
The final **convolved output** is stored in a register and updated **on the rising edge of the clock**, ensuring synchronized data output.

### 4. Reset Behavior
When **reset (`rst_n`) is asserted low**, the convolved output is reset to zero, ensuring a known starting state.

This checker ensures the design's correctness and robustness by testing various input cases, including edge cases and randomized stress testing.


---

### **Checker Test Cases**
The testbench validates the following **critical scenarios**:

### **1. Reset Behavior**
- **Test**: Assert `rst_n = 0` and verify that `convolved_data` is reset to `0`.
- **Expected Output**: `convolved_data = 0`.

### **2. Basic Convolution Check**
- **Test**: Input an image of all `9`s and a kernel of all `1`s.
- **Expected Output**:  
  - Sum: \( 9+9+9+9+9+9+9+9+9 = 81 \)
  - Division by 9: \( 81/9 = 9 \)
  - **`convolved_data` should be `9`**.

### **3. Edge Case – Single Nonzero Pixel**
- **Test**: A single `9` in the last pixel with a kernel containing a `1` in the same location.
- **Expected Output**:  
  - Sum: \( 9 \times 1 = 9 \)
  - Division by 9: \( 9/9 = 1 \)
  - **`convolved_data` should be `1`**.

### **4. Kernel with Different Weights**
- **Test**: Kernel with varying weight factors (e.g., `1,2,0,0,0,0,0,0,0`).
- **Expected Output**:  
  - Ensures correct **weighting in the convolution calculation**.

### **5. Large Values (Max Inputs)**
- **Test**: `image_data` and `kernel` filled with **255**.
- **Expected Output**:  
  - Detects **overflow handling** in `conv3x3`.

### **6. Randomized Testing (600 Iterations)**
- **Test**: Randomized values for `image_data` and `kernel` for stress testing.
- **Expected Output**:  
  - Ensures **robustness** and **numerical accuracy**.

---

### **Testbench Components**
**1. DUT Instantiation**
   - Instantiate the `conv3x3` module with the necessary signals.
   
**2. Clock Generation**
   - A **10 ns clock period** (`#5 clk = ~clk;`).

**3. Reference Model**
   - Implements the **expected convolution operation** for comparison.

**4. Stimulus Application**
   - A **task-based mechanism** (`apply_stimulus`) for structured input testing.

**5. Output Checking**
   - The testbench checker  **compares DUT output** with the reference model.

**6. Simulation Control**
   - Runs all test cases sequentially and prints the results.

---

### *Checker Expected Outputs**
For each test case, the testbench:
1. Verifies **convolution correctness**.
2. Confirms **reset behavior**.
3. Checks **overflow and edge cases**.
4. **Logs mismatches** with detailed error messages.
5. **Ends the simulation** after all tests.

---

## **Deliverables**

-  Complete SystemVerilog checker testbench code**:
-  Includes **DUT instantiation, clock, reset logic, and behavioral model**.
-  Structured test scenarios** validating different operations.
-  Error messages** if mismatches occur, otherwise a pass message.
-  Automatic completion of simulation** using `$finish`.

---

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
