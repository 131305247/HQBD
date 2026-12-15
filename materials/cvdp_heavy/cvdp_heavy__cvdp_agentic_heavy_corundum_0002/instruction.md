The top-level module located at `/code/fpga/lib/eth/example/S10DX_DK/fpga_10g/rtl/eth_mac_quad_wrapper.v` instantiates the `xcvr_ctrl` module, which is not implemented in the project.

The `xcvr_ctrl` module should manage transceiver reconfiguration sequences for high-speed serial links. It must implement a state machine that performs PMA configuration loading, initial adaptation, and continuous adaptation when the PLL locks, while providing a standard reconfiguration interface to the transceiver IP.

Develop the Verilog RTL implementation of the `xcvr_ctrl` module according to the specifications in `/code/docs/specs_xcvr_ctrl.md` and the way the module is instantiated in the design. Add the module in a file `/code/fpga/lib/eth/example/S10DX_DK/fpga_10g/rtl/xcvr_ctrl.v`

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
