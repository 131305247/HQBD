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

Design a `queue` module in SystemVerilog based on the specification provided in `docs/specs.md`. Ensure you fully understand its structure, including parameterized depth and data width. The design should implement a fall-through mechanism where data shifts on a read, ensuring the first word is always available at the output. Support simultaneous read/write operations such that when the queue is empty, a write operation immediately updates the output at index 0. Implement programmable almost-empty and almost-full threshold signals to facilitate proactive flow control. Ensure proper asynchronous reset via `rst_ni`, synchronous clear via `clr_i`, and synchronous operation with `clk_i`. The module must update status signals (empty, full, almost_empty, almost_full) based on the queue pointer and configurable thresholds, and be synthesizable and optimized for hardware deployment. Refer to `docs/specs.md` for detailed implementation requirements, pointer management, and data-shifting logic.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
