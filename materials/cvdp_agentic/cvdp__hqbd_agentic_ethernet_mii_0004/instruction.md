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

Design a SystemVerilog RTL module named `ethernet_mii_tx.sv` in the `rtl` directory. Refer to the specification in `docs/tx_specification.md`, which defines an Ethernet transmitter compatible with the MII interface. The module must accept Ethernet frame data via an AXI-Stream interface and transmit it over a 4-bit MII data interface (`mii_txd_out`) along with an accompanying transmit enable signal (`mii_tx_en_out`).

The design must include:

1. FIFO logic for clock domain crossing (CDC) between the AXI-Stream and MII transmit domains. Use the existing FIFO module (`rtl/ethernet_fifo_cdc.sv`) to instantiate and integrate into the `ethernet_mii_tx` top module. The FIFO should support full-frame buffering of up to 1518 bytes and maintain synchronization across domains using dual-clock FIFO techniques.

2. TX logic to convert AXI data into MII format. This includes sending the preamble, start frame delimiter (SFD), payload, and CRC. The CRC must be calculated using the Ethernet CRC-32 polynomial with bit reversal as per standard Ethernet conventions. The transmit state must be managed with a finite state machine (FSM).

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
