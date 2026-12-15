Modify the given SystemVerilog testbench to add a **checker** to validate the output of an **image rotation module** that rotates an input matrix by **0°, 90°, 180°, or 270°**. The stimulus is provided, and the new checker implementation should verify that the **DUT (Design Under Test)** correctly transforms the input image according to the expected rotation behavior.

---

## **Design Specifications**

### **1. Parameterization**
| Parameter     | Description                                       | Default Value         |
|---------------|---------------------------------------------------|-----------------------|
| `IN_ROW`      | Number of input image rows                        | `3`                   |
| `IN_COL`      | Number of input image columns                     | `2`                   |
| `OUT_ROW`     | Number of output rows (`max(IN_ROW, IN_COL)`)     | `max(IN_ROW, IN_COL)` |
| `OUT_COL`     | Number of output columns (`max(IN_ROW, IN_COL)`)  | `max(IN_ROW, IN_COL)` |
| `DATA_WIDTH`  | Bit width of each pixel value                     | `8`                   |

### **2. Functionality**
- The module **performs a 2D image rotation** of an `IN_ROW × IN_COL` image matrix based on the `rotation_angle`.  
- The design is **fully combinational**, meaning that the output **image_out** is produced **immediately** when `image_in` and `rotation_angle` are applied.  
- If the **input image is not square**, the module **pads it with zeros** to form a square matrix before rotation.  
- The input and output images are represented as **flattened 1D arrays**.  

### **3. Rotation Behavior**
| Rotation Angle (`rotation_angle`) | Transformation                                           |
|-----------------------------------|----------------------------------------------------------|
| `00` (Clockwise 90°)              | **Transpose** the image, then **reverse the rows**       |
| `01` (Clockwise 180°)             | **Reverse both rows and columns**                        |
| `10` (Clockwise 270°)             | **Transpose** the image, then **reverse the columns**    |
| `11` (0°)                         | **Output matches input (Pass-through the padded image)** |

---

## **Image Processing and Transformation**

### **1. Example of Image Matrix Flattening**

Suppose you have Image matrix:

- **Image Matrix (3x2)**:

```text
| a11  a12 |
| a21  a22 |
| a31  a32 |
```

The flattened representation of this image matrix will be as follows:

- **Flattened Image Matrix (3x2)**:

```text
image matrix = {a32, a31, a22, a21, a12, a11}
```

### **2. Input Padding for Non-Square Images**
- If `IN_ROW ≠ IN_COL`, the module **pads the image with zeros** to create a `max(IN_ROW, IN_COL) × max(IN_ROW, IN_COL)` square matrix.  
- **Example (3×2 image padded to 3×3):** 


- **Input Image (3x2)**:

```text
| a11  a12 |
| a21  a22 |
| a31  a32 |
```

- **Padded Image (3x3)**:

```text
| a11  a12  0|
| a21  a22  0|
| a31  a32  0|
```

---

## **Module Interface**

### **Inputs**
- `rotation_angle [1:0]` - Defines the rotation:  
  - `00` → 90°  
  - `01` → 180°  
  - `10` → 270°  
  - `11` → 0°  
- `image_in [(IN_ROW*IN_COL*DATA_WIDTH)-1:0]` - Input image matrix.  

### **Outputs**
- `image_out [(OUT_ROW*OUT_COL*DATA_WIDTH)-1:0]` - Rotated image output.  

---

## **Testbench Requirements**

### **1. Instantiation**
- `image_rotate` is already instantiated as `image_rotate_inst` with input/output connections.  

### **2. Testbench Components**

#### **Parameters**
- `IN_ROW`, `IN_COL`: Input Image dimensions for rotation.  
- `OUT_ROW`, `OUT_COL`: Output Image dimensions, determined dynamically.  
- `DATA_WIDTH`: Bit width per pixel.  

#### **Signals**
- `rotation_angle`: Defines the angle of rotation (`00`, `01`, `10`, `11`).  
- `image_in`: Input image matrix, applied to the DUT.  
- `image_out`: Output image matrix, expected to match rotated input.  
- `image_out_expected`: Expected rotated output for verification.  
- `image_out_matched`: Indicates whether `image_out` matches the expected result.  

### **3. Design Under Test (DUT)**
- The **stimulus generator** is already provided, which applies `image_in` and `rotation_angle` to the DUT.
- The testbench should focus on writing a checker that verifies correctness.

### **4. Checker Functionality**
- Implement a **checker logic** that:
  - Computes the **expected rotated image** using a **reference model**.
  - Compares DUT output (`image_out`) against the expected result (`image_out_expected`).
  - Reports errors using `$error` when mismatches occur.

### **5. Test Procedure**
- Iterate through **multiple test cases**, each with:
  - A **randomly selected or predefined** input image.  
  - A **randomly generated rotation angle** using `$urandom_range(3,0)`.  
  - Computation of the **expected rotated image** using a reference model.  
  - **Comparison of DUT output** with expected output.  
  - **Logging results** (pass/fail).

---

## **Expected Deliverables**
- **SystemVerilog checker** that verifies the `image_rotate` module's output against expected results.


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
