Modify the given SystemVerilog testbench to add a **checker** to validate the output of a **matrix multiplier module** `matrix_multiplier`, which performs matrix multiplication for configurable dimensions. The **stimulus already is provided** in the given testbench, and the checker should be added to verify that the **DUT (Design Under Test)** correctly computes the output matrix based on matrix multiplication rules.

---

## **Design Details**

### **1. Parameterization**
- **ROW_A**: Number of rows in Matrix A (default: 2).  
- **COL_A**: Number of columns in Matrix A (default: 3).  
- **ROW_B**: Number of rows in Matrix B (default: 3).  
- **COL_B**: Number of columns in Matrix B (default: 2).  
- **INPUT_DATA_WIDTH**: Bit-width of the input matrix elements (default: 8).  
- **OUTPUT_DATA_WIDTH**: Bit-width of the output matrix elements, computed as `(INPUT_DATA_WIDTH * 2) + $clog2(COL_A)`.  

### **2. Functional Behavior**
1. **Matrix Multiplication**:  
   - The module computes the output matrix `matrix_c` as `matrix_c = matrix_a * matrix_b`.  
   - The final result is stored in `matrix_c` as a **flattened 1D array**.

2. **Continuous Input Processing**:  
   - The design supports **continuous input processing** without waiting for prior computations to complete.  
   - New values for `matrix_a` and `matrix_b` can be applied **on every cycle** when `valid_in` is asserted.  

3. **Latency**:  
   - The valid output (`valid_out`) is asserted **after `log2(COL_A) + 2` cycles** from a valid input (`valid_in`).  

4. **Control Signal Behavior**:  
   - **Reset (`srst`)**: Clears all registers and resets output to zero.  
   - **Input Valid (`valid_in`)**: Indicates that `matrix_a` and `matrix_b` contain valid input data.  
   - **Output Valid (`valid_out`)**: Indicates when `matrix_c` contains valid output data.  

---

## **3. Inputs and Outputs**
- **Inputs**:
  - `clk`: Clock signal.  
  - `srst`: Synchronous reset (active high).  
  - `valid_in`: Active-high signal indicating valid input.  
  - `matrix_a`: Flattened 1D representation of input Matrix A.  
  - `matrix_b`: Flattened 1D representation of input Matrix B.  

- **Outputs**:
  - `valid_out`: Active-high signal indicating valid output.  
  - `matrix_c`: Flattened 1D representation of the result Matrix C.  

## **4. Example of Matrix Flattening**

Suppose you have two input matrices A and B to multiply:

- **Matrix A (2x3)**:

```text
| a11  a12  a13 |
| a21  a22  a23 |
```

- **Matrix B (3x2)**:

```text
| b11  b12 |
| b21  b22 |
| b31  b32 |
```

The resulting output matrix from the multiplication of the above matrices would be:

- **Matrix C (2x2)**:

```text
| c11  c12 |
| c21  c22 |
```

The flattened representation of these matrices will be as follows:

- **Flattened Matrix A (2x3)**:

```text
matrix_a = {a23, a22, a21, a13, a12, a11}
```

- **Flattened Matrix B (3x2)**:

```text
matrix_b = {b32, b31, b22, b21, b12, b11}
```

- **Flattened Matrix C (2x2)**:

```text
matrix_c = {c22, c21, c12, c11}
```

---

## **Testbench Requirements**

### **1. Instantiation**
- `matrix_multiplier` is already instantiated as `matrix_multiplier_inst`, with all input and output signals connected.

### **2. Clock Generation**
- The testbench operates with a **500 MHz clock** (2 ns period). 

### **3. Testbench Components**

#### **Parameters**
- `ROW_A`, `COL_A`, `ROW_B`, `COL_B`: Define matrix dimensions.  
- `INPUT_DATA_WIDTH`, `OUTPUT_DATA_WIDTH`: Define element sizes.  

#### **Signals**
- `clk`: Clock signal.  
- `srst`: Synchronous reset.  
- `valid_in`: Input valid signal.  
- `matrix_a`: Input matrix A.  
- `matrix_b`: Input matrix B.  
- `valid_out`: Output valid signal.  
- `matrix_c`: Output matrix C.  
- `matrix_a_queue`: **Queue** storing input matrices A.  
- `matrix_b_queue`: **Queue** storing input matrices B.  
- `matrix_c_queue`: **Queue** storing output matrices C.  
- `matrix_c_expected`: Expected output matrix for verification.  

---

## **4. Use of Queues and checker functionality**
- **Queues enable continuous input processing without waiting for prior results.**  
- This allows **new inputs to be applied every clock cycle**, while previous results are still in computation.  
- The process works as follows:  
  1. **When `valid_in` is asserted**, push `matrix_a` and `matrix_b` into `matrix_a_queue` and `matrix_b_queue`.  
  2. **After `log2(COL_A) + 2` cycles**, when `valid_out` is asserted:  
     - Pop the corresponding matrices from `matrix_a_queue` and `matrix_b_queue`.  
     - Compute `matrix_c_expected` using standard matrix multiplication rules.  
     - Compare `matrix_c_expected` with `matrix_c`.  
  3. If a mismatch occurs, log an error using `$error`.  
  4. Continue monitoring until all expected computations have been verified.  

---

## **5. Simulation Control**
- Use `$display` statements to log test case execution.  
- Print a message if all cases pass. Otherwise, report errors.  

---

## **Expected Deliverables**
- **SystemVerilog checker** that uses the given stimulus and includes logic to verify the `matrix_multiplier` module’s output against expected results.  

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
