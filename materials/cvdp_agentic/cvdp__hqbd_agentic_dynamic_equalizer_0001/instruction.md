You are a language model that has the following file operations available at your disposal:
  - **List files in a directory** by running one of the following commands: 
    - `ls`
    - `tree`
  - **Read files** by using:
    - `cat <filename>`
  - **Write files** by using:
    - `echo <content> > <filename>`
  - **Edit files** by using:
    - `sed -i 's/old_text/new_text/g' <filename>`
  - **Compile Verilog** by using `iverilog` such as:
    - `iverilog -o <output_filename>.out -g2012 <verilog_code_file> <verilog_testbench_file>`
  - **Run Simulation** by using:
    - `vvp <output_filename>.out`
  - **Find current working directory** by using:
    - `pwd`

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of:
  - Thought (thinking process of the step you're going to take
  - Action (the command you will be running to get more details/context that's helpful to solve the problem)
  - Observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format:
  - Thought (the summary of what you did and some introduction of the patch file itself)
  - Patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Design a SystemVerilog `dynamic_equalizer` (in `rtl/dynamic_equalizer.sv`) module, using signed fixed-point notation Q2.13 for all data signals. Refer to the specification files located in the `docs/` directory. These files contain the definition of the dynamic equalizer’s structure, the specifications of its internal modules, and a description of common algorithms used for error calculation. Review the specifications carefully and implement the modules using the LMS (Least Mean Squares) algorithm. Since the internal modules of the `dynamic_equalizer` do not yet exist, you are required to develop them as well (should be defined within `rtl/error_calc.sv` and `rtl/coeff_update.sv`).

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
