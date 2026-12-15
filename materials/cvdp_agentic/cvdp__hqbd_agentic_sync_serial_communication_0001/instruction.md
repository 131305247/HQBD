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

Design an `sync_serial_communication` with binary to gray code conversion module in SystemVerilog. Refer to the specification provided in `docs/sync_serial_communication_spec.md` to implement the RTL. The specification describes a module that takes 64 bit input data input and performs various transmit & receive operations on it based on a 3-bit selection signal. It also requires generating a Gray-coded version of the receive data.

**1. Hierarchical Design**

- The top-level module is `sync_serial_communication_tx_rx`, integrating `tx_block`, `rx_block`, and `binary_to_gray_conversion`.
- `tx_block` (transmitter) serializes and transmits data.
- `rx_block` (receiver) deserializes the data.
- `binary_to_gray_conversion` converts the received binary data into Gray code.

**2. Functional Details**

- **`tx_block` (Transmitter):**

    - Serializes `data_in` based on `sel`.
    - Supports 8-bit, 16-bit, 32-bit, and 64-bit transmission.
    - Generates a serial clock .

- **`rx_block` (Receiver):**

    - Deserializes output of  `tx_block` and reconstructs `data_out`.
    - Uses a counter to track received bits.


- **binary_to_gray_conversion:**

    - Converts `data_out` to Gray code when `done` is asserted.

**3. Timing & Synchronization**

- The system is synchronous to `clk`, with a serial clock  for RX operations.
- Reset (`reset_n`) initializes registers and buffers.
- `done` is asserted upon completion of transmission/reception.

The code should be well-documented with clear comments explaining the functionality of each major block. Follow best practices in SystemVerilog coding to ensure readability, reusability, and maintainability.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
