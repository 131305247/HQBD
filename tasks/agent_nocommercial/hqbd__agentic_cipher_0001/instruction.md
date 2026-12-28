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

Design a `cipher` module in SystemVerilog based on the specification provided in `docs/specs.md`. Ensure you fully understand its structure, including its Feistel-based encryption mechanism with an 8-round iterative transformation. The design should partition the 32-bit `data_in` into two 16-bit halves (`left` and `right`), apply a round function (`f_function`) to process the right half with a dynamically generated subkey, and XOR the result with the left half before swapping them. Implement a state machine with three states (`IDLE`, `ROUND`, `FINISH`) to control encryption flow, handling input data when `start` is asserted and signaling completion via the `done` output. Use a key schedule to generate unique round keys via bitwise rotation and XOR with the round index. Ensure synchronous operation with `clk` and asynchronous reset via `rst_n`. The final encrypted output should be correctly swapped and assigned to `data_out` at the end of all rounds. Implement proper reset handling, FSM state transitions, and ensure the module is synthesizable and optimized for hardware deployment. Refer to `docs/specs.md` for detailed implementation requirements, state transitions, and key schedule handling.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
