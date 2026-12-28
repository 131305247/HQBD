I have a set of modules associated with the RGMII (Reduced Gigabit Media Independent Interface) PHY interface located in the directory:
`/code/rtl/rgmii_phy_if`

These modules implement the receive and transmit logic of the RGMII protocol, converting between the GMII interface used by a MAC and the RGMII interface used by a PHY. The modules of interest for developing the testbench stimulus in the above directory are as follows:
  - `rgmii_phy_if.v`
  - `ssio_ddr_in.v`
  - `oddr.v`
  - `iddr.v`


The module `rgmii_phy_if.v` is the top-level RTL that instantiates and integrates the supporting components listed above to provide complete bidirectional GMII ↔ RGMII signal translation. It also handles speed-specific clock enable generation and reset synchronization.

Kindly analyze the functionality of these modules and their interconnect within the top-level module `rgmii_phy_if.v`. Based on this analysis, develop a Verilog testbench named `tb_rgmii.v`. such that the code coverage of the DUT instantiated in the TB achieves at least 85%.

The developed TB must be named as `tb_rgmii.v` and be located in a separate directory called verif in the location `/code/`.

The TB must contain the various test cases that will rigorously test the top module. At the same time, ensure to display the appropriate signals for each of the test cases, without any validation mechanism associated with them.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
