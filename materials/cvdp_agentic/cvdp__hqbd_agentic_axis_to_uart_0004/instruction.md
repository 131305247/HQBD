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
  - **Update the contents of a text file from old content to new content**
    - `sed -i  "problematic_line_number s/problematic_statement/non_problematic_statement/" Buggy_RTL_code.sv`
  - **To access a specific line of the file**
     - `awk 'NR==line_number' file_name.sv`

You will be given a prompt, and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach: 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Design a `uart_rx_to_axis` module in SystemVerilog. Refer to the specification provided in `docs/uart_rx_to_axis_specs.md` and ensure you fully understand its content. The specification details the module’s parameterization for clock frequency (`CLK_FREQ`), UART bit rate (`BIT_RATE`), word size (`BIT_PER_WORD`), optional parity (0 for none, 1 for odd, 2 for even), and configurable stop bits (`STOP_BITS_NUM`). It also describes the finite state machine (FSM) that controls the reception process through states such as IDLE, START, DATA, PARITY, STOP1, STOP2, and OUT_RDY. The module must interface with a serial UART input (`RX`), detect and sample the start bit, data bits (received LSB first), an optional parity bit, and stop bit(s); then reconstruct the parallel data and output it on an AXI-Stream interface (using `tdata`, `tuser` for parity error indication, and `tvalid`). Proper timing is achieved by using a clock counter computed with the formula:

```
Cycle_per_Period = (CLK_FREQ * 1,000,000) / BIT_RATE
```

Implement the full RTL code that handles:
- Detection of the start bit (using falling-edge detection),
- Sampling of the incoming bits according to the UART timing,
- Correct ordering of data bits using an appropriate shift register implementation,
- Parity computation and verification when enabled,
- Generation of AXI-Stream outputs with correct data (`tdata`), parity error flag (`tuser`), and valid strobe (`tvalid`),
- Proper reset behavior that returns the FSM to the IDLE state.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
