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

Your task is to modify the existing RTL design based on the provided specifications to improve Quality of Results (QoR) such as timing, area, or power efficiency. Ensure the modifications are verified against the provided testbench and meet the updated specifications.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Develop assertion properties to verify the liveness properties of the FSM in the `rtl/blake2s_core` module. These assertions must ensure that each FSM state is reachable from its expected previous state under valid conditions.

Target the FSM states held by the `blake2s_ctrl_reg` signal: `{CTRL_IDLE, CTRL_INIT_ROUND, CTRL_G_ROW, CTRL_G_DIAGONAL, CTRL_COMP_DONE, CTRL_FINISH}`.

The following requirements must be addressed:
- The properties must be placed in a separate module named `blake2s_core_state_liveness_check`, which instantiates `blake2s_core` as the Device Under Test (DUT).  
- The properties must directly reference internal DUT signals for verification.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
