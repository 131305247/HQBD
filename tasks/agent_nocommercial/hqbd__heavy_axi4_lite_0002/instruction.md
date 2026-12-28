The top-level module located at `rtl/axi_ram_wr_rd_if.sv` instantiates the `axi_ram_rd_if` module, which is not implemented in the project.
The `axi_ram_rd_if` module should implement an AXI  read interface with configurable data and address widths. It must support FIXED, INCR, and WRAP burst types, as well as narrow read operations. 
Develop the Verilog RTL implementation of the `axi_ram_rd_if` module according to the specifications in `docs/spec_axi_ram_rd_if.md` and the way the module is instantiated in the design

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
