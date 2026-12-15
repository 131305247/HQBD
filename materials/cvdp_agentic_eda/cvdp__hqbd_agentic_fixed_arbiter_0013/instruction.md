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

I have a specification for a `fixed_priority_arbiter` module in the docs directory and a testbench that only generates a stimulus for that design. Modify the System Verilog testbench `fixed_priority_arbiter_tb.sv` in the verif directory to verify the results of the design in the `fixed_priority_arbiter` module.

### Add the following in the generated testbench:

**Add logic to verify the correctness of the outputs**
For each test case, compare the `grant`, `grant_index`, and `valid` outputs with the expected values based on the `req` and `priority_override` inputs.

**Enhance the existing `run_test` task**
Modify the task to:
- Check if the `grant` output is **one-hot encoded**.
- Ensure that `grant_index` matches the granted bit position.
- Validate that `valid` is asserted only when a request or override is active.

**Print meaningful test result messages**
- Display a **"PASS"** message for each successful test case.
- Display a **"FAIL"** message with detailed debug output if the outputs do not match expectations.
- Use `$error` to exit the simulation immediately on failure.

**Include reset behavior validation**
- After reset, confirm that all outputs (`grant`, `grant_index`, `valid`) are cleared to zero.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
