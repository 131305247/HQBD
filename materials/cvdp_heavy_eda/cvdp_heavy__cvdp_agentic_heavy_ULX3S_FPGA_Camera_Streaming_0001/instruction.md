I have an HDMI transmitter implementation consisting of two main modules:
1. **hdmi_device** (top-level module)
2. **tmds_encoder** (sub-module)

The RTL files are located in `/code/src/`, and the modules implement the following key functionality:
- TMDS encoding of 8-bit RGB channels into 10-bit DC-balanced codes
- Parallel-to-serial conversion with configurable DDR/SDR output
- Proper generation of sync and blanking intervals
- Support for both HDMI and legacy DVI control symbol formats

**Required Testbench Development:**

1. **Testbench Location:**
   - Create `tb_hdmi_device.sv` in `/code/src/`
   - The testbench should instantiate the top-level `hdmi_device` module as `dut`

2. **Testbench Requirements:**
   - Achieve at least 93% code coverage
   - Include comprehensive stimulus generation for all functional scenarios
   - Display relevant signal values during simulation.

3. **Key Test Cases to Implement:**
   - Active video transmission with various RGB patterns
   - Blanking period behavior with all sync combinations
   - Color bar test pattern generation
   - Random data stress testing
   - Transition testing between blanking and active periods

4. **Clock Requirements:**
   - Pixel clock (pclk) at 100MHz
   - TMDS clock at 10× pclk for SDR (1GHz) or 5× for DDR (500MHz)

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
