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

Develop assertion properties to verify the sanity of the `blake2s_core` module. These assertions must ensure that the module behaves as expected under its intended usage.

The assertion properties must cover the following behaviors:

1. The module must not be set to ready immediately after an `update` operation has started.  
2. The module must be ready 24 cycles after an `update` operation has started.  
3. The module must not be set to ready immediately after a `finish` operation has started.  
4. The module must be ready 24 cycles after a `finish` operation has started.

Since we are verifying the expected behavior under the intended usage of the design, use helper assumptions alongside the assertion properties to constrain and validate correct usage patterns:

1. An operation is considered ongoing once the module becomes ready and one of `init`, `update`, or `finish` is activated. The module must remain not ready until the operation completes. No new operation may be started while the module is not ready.

The following implementation requirements must be met:

- The assertion properties must be placed in a separate module named `blake2s_core_finish_and_update_sanity_check`, which instantiates `blake2s_core` as the Device Under Test (DUT).  
- The properties must reference internal DUT signals directly for verification.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
