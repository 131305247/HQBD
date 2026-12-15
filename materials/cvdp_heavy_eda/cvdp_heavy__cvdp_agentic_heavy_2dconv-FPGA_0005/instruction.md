I have a convolution implementation consisting of a single top-level module:

1. **Convolutor** (top-level module)

The RTL file (`Convolutor.v`) is in `/code/src/verilog/Modules/Convolutor/` and the module implements:

* 3-tap convolution: multiplies and accumulates three signed 8-bit inputs (`i_dato0`, `i_dato1`, `i_dato2`) with a 3-element kernel loaded at runtime
* Kernel/image mode select via `i_selecK_I`
* Input handshake via `i_valid` and synchronous active-low reset `i_reset`
* Single-ended clock interface `i_CLK`, with parameterizable period
* Output a signed convolution result on `o_data`, with pipeline latency

**Required Testbench Development:**

1. **Testbench Location & Name**

   * Create `tb_convolutor.sv` in `/code/src/verilog/Test benches/`
   * Instantiate `Convolutor` as `dut`

2. **General Testbench Requirements**

   * Achieve at least **89% code coverage**
   * Use a 100 MHz clock (`CLK_PERIOD = 10 ns`) and generate reset pulses
   * Create stimulus generation logic that drives different input sequences to the dut

3. **Key Test Sequences to Implement**

   * **Load Kernel**

     * Drive `i_selecK_I=0` and valid cycles to load a known 3-tap kernel (e.g. `[0 32 0]`, `[32 -128 32]`, `[0 32 0]`)
   * **Load Image & Check Results**

     * Switch `i_selecK_I=1` and apply a small image patch (e.g. all 127’s, then \[127,127,126])
     * After each valid, compare `o_data` to a simple reference model in the testbench
   * **Default-SelectKI Case**

     * Drive `i_selecK_I` to `1’bx` to verify behavior when the select line is unknown
   * **Randomized Stress Testing**

     * Run a loop of at least 5 random valid cycles with random data and random `i_selecK_I` values; check that `o_data` never glitches out of bounds
   * **Pipeline Flush & Reset**

     * After stimulus, assert `i_reset` again, then deassert; verify that the output pipeline clears and no stale data emerges
   * **Boundary & Corner Cases**

     * Kernel all zeros, max/min data values, back-to-back mode switches

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
