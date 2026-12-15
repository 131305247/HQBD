Modify the SystemVerilog testbench for a Sobel filter module named `sobel_filter` to verify edge detection on a stream of pixel data. The Sobel filter design calculates the gradient magnitude using a 3x3 pixel window and determines whether the edge strength exceeds a predefined threshold `THRESHOLD=128`. The testbench should validate the results for the design across various input scenarios, including edge cases, and ensure proper synchronization of different input signals. The stimulus for testing the design is already provided, and based on this given list of test cases, the testbench should be modified to add checkers that thoroughly test the module's capability to perform edge detection on a stream of pixel data

#### Inputs:
- `clk`: Clock signal for synchronization. The design is synchronized to the positive edge of this clock.
- `rst_n`: Active-low asynchronous reset. Clears internal buffers, counters, and outputs.
- `pixel_in [7:0]`: 8-bit input pixel data.
- `valid_in`: An active-high signal that indicates the validity of the `pixel_in` data.

#### Outputs:
- `edge_out [7:0]`: 8-bit output indicating the presence of an edge (255 for an edge, 0 otherwise).
- `valid_out`: An active-high signal that indicates when `edge_out` is valid.

### **1. Overview of the Sobel Filter Algorithm:**

The Sobel filter detects edges in an image by first computing the gradients in the horizontal (`Gx`) and vertical (`Gy`) directions, then calculating the gradient magnitude (`|Gx| + |Gy|`) and comparing it to a threshold to determine whether a pixel is part of an edge. The `THRESHOLD` is set to a default value of 128 which defines the threshold for edge detection. Pixels with gradient magnitudes greater than this value are classified as edges.  

A 3x3 window of pixels is sent as a continuous stream of inputs through `pixel_in`, and `valid_in` remains high while pixels are supplied. The module uses a 3x3 buffer to store pixel data, ensuring it only outputs valid results once the buffer is fully populated with 9 pixels. Pixels are shifted sequentially to store new incoming pixels. (The input is sent row by row, left to right. Starting from the top row, the traversal proceeds to the bottom row.) The filter performs convolution when the buffer is fully populated and outputs the result. After processing each window, the module clears the buffer and waits for the next set of 9 pixels. Buffer is also cleared when reset is asserted. Assume that the handling of overlapping windows is handled externally, and this design processes each window as a new one (no storing of pixels from the previous window). If `valid_in` is deasserted midstream (before the completion of a full window), the design discards the stored partial window to begin a new calculation at the next `valid_in`.

### **2. Expected Behavior**
The Sobel filter module adheres to the following specifications:  

- **Valid Signal Assertion:**  
   - The `valid_out` signal is asserted (`1`) for 1 clock cycle only when the buffer is fully populated with 9 pixels (9 clock cycles after `valid_in` for the first pixel). During initialization (first 8 clock cycles), `valid_out` remains `0`.  

- **Accurate Gradient Computation:**  
   - The gradients `Gx` and `Gy` are calculated using the Sobel kernels with proper handling of signed arithmetic. Each pixel in the 3x3 window is multiplied by the kernel coefficient corresponding to its relative position in the Sobel kernel. For example:
        - The pixel stored in the top-left corner of the buffer is multiplied by -1 (top-left coefficient in the Gx kernel).
        
Then the results are added to compute Gx and Gy and obtain the gradient magnitude.
    
```
     Gx Kernel:     Gy Kernel:
     [-1  0  +1]    [-1  -2  -1]
     [-2  0  +2]    [ 0   0   0]
     [-1  0  +1]    [+1  +2  +1]
```  
   - The `edge_out` signal should classify pixels as edges (`8'd255`) if the gradient magnitude (`|Gx| + |Gy|`) exceeds the `THRESHOLD`. Otherwise, classify as non-edges (`8'd0`). `edge_out`  and `valid_out` should remain zero until the value from a computation is updated.

---

## Testbench Requirements:

### Module Instantiation:
- The Sobel filter module is already instantiated as `dut`, with all input and output signals connected for testing.

### Existing Input Stimuli:
1. **Pixel Stream Generation:**
   - The existing testbench generates a stream of 8-bit pixel values (`pixel_in`) and asserts `valid_in` when pixel data is valid.
   - It includes edge cases like:
     - Uniform pixel values (all zeros, all maximum values).
     - Pixel gradients (e.g., increasing or decreasing values across the 3x3 window).
     - Random pixel values to simulate real-world scenarios.
2. **Synchronization:**
   - The testbench contains test cases that reset `valid_in` after loading a 3×3 block of pixels and tests that continuously assert `valid_in` for multiple input windows. Additionally, it resets `valid_in` mid-stream to cover all possible scenarios.

3. **Clock and Reset Behavior**:
   - A continuous clk signal is already generated.
   - An active-low asynchronous reset (`rst_n`) is set to clear all internal states (e.g., pixel buffer, counters, outputs) at the start and between input windows.

### Output Calculation and Control Signal Validation:
  -  **Control Signal Valid:** When the buffer is fully populated with 9 pixels (9 clock cycles after `valid_in` for the first pixel), the testbench must validate that the control signal `valid_out` is asserted (`1`) for 1 clock cycle. 
  - **Reference Implementation of `edge_out`:** Reference calculation of the Sobel-based filtering of the complete set of 3*3 pixels must be generated based on the threshold value and the kernel coefficient.
  - The testbench must validate the outputs of a continuous stream of valid pixels by monitoring the assertion of `valid_in` continuously. When `valid_in` remains consistently asserted after a full window is completed, the consistency of the output value `edge_out` must be checked. 
  - The testbench must validate that no output signal (`valid_out`& `edge_out`) is asserted when the `valid_in` is de-asserted mid-stream (not all 9 pixels are streamed).
  
### Latency Validation: 
- The output `edge_out` is valid when the `valid_out` is set to 1. After the  `valid_in` is set, it takes a total of 3*3 ( total number of pixels) clock cycles for the `valid_out` and `edge_out` to be generated. The testbench must include the validation of the latency for the generated output. 

### Simulation Control
- Execute the checkers using procedural blocks, monitoring the process with appropriate delays and synchronization methods.
- Use $display for logging results and $error for mismatches to facilitate debugging.

### Test Procedure

1. Initialization and Reset: An initial reset to the DUT is already applied before starting the test sequence.
2. Use the test cases provided, including random values of the pixels, where `valid_in ' is triggered at different points in time as inputs to the design.
3. Calculate the output value as a reference implementation based on the coefficients in the Gx and Gy kernel and threshold values.
4. The output `valid_out` and `edge_out` must be checked against the reference implementation
5. Validate the latency calculated against the expected latency for the generated output.  

### Deliverables
Provide a **modified SystemVerilog testbench** that effectively verifies the `sobel_filter` module to ensure its correct functionality in filtering a 3*3 set of input pixels using the already provided set of input scenarios. 

## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
