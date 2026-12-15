You are a language model that has the following file operations available at your disposal:
  - **List files in a directory** by running one of the following commands: 
    - `ls`
    - `tree`
  - **Read files** by using:
    - `cat <filename>`
  - **Write files** by using:
    - `echo <content> > <filename>`
  - **Compile Verilog** by using `iverilog` such as:
    - `iverilog -o <output_filename>.out -g2012 <verilog_code_file> <verilog_testbench_file>`
  - **Run Simulation** by using:
    - `vvp <output_filename>.out`
  - **Find current working directory** by using:
    - `pwd`

  You will be given a prompt and your task is to understand it and solve the given issue by using the commands mentioned above as needed. In the final step, create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a AXI4Lite to PCIe config module `axi4lite_to_pcie_cfg_bridge.sv` available in the `rtl` directory. Please modify the module by adding SystemVerilog Assertions (SVA) to check its internal functionality comprehensively. The assertions should verify the following conditions:

**awready_assertion** – 
- Ensures (`awready`) asserts within 2 cycles after (`awvalid`) is asserted.

**wready_assertion** – 
- Checks that (`wready`) asserts within 2 cycles after (`wvalid`) is asserted.

**bvalid_assertion** – 
- Verifies that (`bvalid`) asserts within 5 cycles after both (`awvalid and wvalid`) handshake.

**rvalid_assertion** – 
- Ensures (`rvalid`) asserts within 10 cycles after an (`arvalid and arready`) handshake.

**arready_assertion** – 
- Checks that (`arready`) asserts within 2 cycles after (`arvalid`) is asserted.

**rvalid_deassertion** – 
- Ensures (`rvalid`) deasserts within 3 cycles after (`rready`) is asserted.

**bvalid_deassertion** – 
- Checks that (`bvalid`) deasserts within 3 cycles after (`bready`) is asserted.

**arready_deassertion** – 
- Ensures (`arready`) deasserts within 5 cycles after (`arvalid and arready`) handshake.

If any of these conditions are violated during simulation, an appropriate error message should be displayed.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
