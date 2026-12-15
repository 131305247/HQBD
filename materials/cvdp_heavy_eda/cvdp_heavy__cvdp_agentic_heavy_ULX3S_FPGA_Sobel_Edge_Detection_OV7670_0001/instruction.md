I have a Sobel-convolution RTL implementation in `/code/src/` consisting of:

1. **sobel_convolution** (top-level)  
2. **asyn_fifo** (cross-clock FIFO which internally implements and instantiates a dual-port synchronous RAM)  

They implement:
- RGB to grayscale conversion and pipelined 3×3 Sobel filtering (X and Y kernels)  
- Window buffering via internal dual_port_sync instances inside the FIFO  
- Asynchronous FIFO handshake between write (`clk_w`) and read (`clk_r`) domains  
- Data-available gating based on `data_count_r_sobel`  

**Required Testbench Development:**

1. **Location & Naming**  
   - Testbench File: `/code/src/tb_sobel_convolution.sv`  
   - Instantiate the top-level `sobel_convolution` as `dut`

2. **Coverage**  
   - Target ≥ 96% code coverage across all branches  

3. **Clocks**  
   - Write clock (`clk_w`): 50 MHz (20 ns period)  
   - Read clock (`clk_r`): ~33 MHz (15 ns period)

4. **Key Test Cases to Implement**  
   - **Reset**: To verify all outputs (including FIFO flags) clear to zero when `rst_n=0`  
   - **Gradient**: 3 × 640-pixel ramp via `test_image` 
   - **Edge**: Sharp-edge frame via `edge_image` 
   - **Uniform**: Flat image via `uniform_image`
   - **FIFO underflow**: Reads FIFO when empty  
   - **FIFO overflow**: Drives > 2<sup>`FIFO_DEPTH_WIDTH`</sup> writes  
   - **Threshold gating**: Toggles `data_count_r_sobel` below/above the enable threshold

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
