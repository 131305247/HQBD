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
  - **Update the file content** by using:
    - `sed -i '3s/old/new/' file.txt`
  - **Find current working directory** by using:
    - `pwd`

  You will be given a prompt and your task is to understand it and solve the given issue by using the commands mentioned above as needed. In the final step, you should create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Implement an Ethernet MAC TX subsystem in `rtl/ethernet_mac_tx.sv`, integrating with a dual-port memory (DP-RAM) module for frame data buffering, as specified in `docs/tx_mac_specification.md`.

**Step 1:**  
- Implement the Dual-Port RAM module in `rtl/ethernet_dp_ram.sv` with:
  - Single-clock operation using `clk_in`
  - Two access ports:
    - **Port 0 (Configuration Port):**
      - Inputs: `addr0_in` (word-aligned address), `data0_in`, and `wr0_in`
      - Output: `data0_out` (data available after one clock cycle delay)
    - **Port 1 (Transmit Port):**
      - Input: `addr1_in` for sequential reading
      - Output: `data1_out` (data available with one clock cycle read latency)
      
**Step 2:**  
- Implement the Ethernet MAC TX subsystem in `rtl/ethernet_mac_tx.sv` with DP-RAM integration, including:
  -  Configuration Interface.
  - **Operational Modes:**
    - **Normal Mode:** Program complete frame data (MAC addresses and payload) before triggering transmission
    - **MAC Program Mode:** Update only the MAC addresses and reuse previously programmed payload data by asserting the PROGRAM bit with the BUSY indicator
  - **AXI-Stream Interface:**
    - Generate outputs: `axis_tdata_out` (32-bit), `axis_tstrb_out` (4-bit), `axis_tvalid_out`, and `axis_tlast_out`
    - Respect the `axis_tready_in` signal for flow control
  - **Interrupt Generation:**
    - Generate an interrupt upon complete frame transmission if enabled via register 0x07F8

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
