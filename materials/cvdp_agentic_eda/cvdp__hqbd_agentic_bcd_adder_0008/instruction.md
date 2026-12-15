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

I have a SystemVerilog testbench named `tb_bcd_adder.sv` in the verif directory, which currently provides basic stimulus for a BCD adder module called `bcd_adder`. The design specification for the adder is located in the docs directory named `bcd_adder_spec.md`. Create a testbench to include checker logic that verifies the outputs of the `bcd_adder` against expected values, as well as maintain coverage metrics and pass/fail summaries.

Modify the existing testbench `tb_bcd_adder.sv` by:

- **Adding Coverage Tracking**
     - Keep track of total, passed, and failed tests.
- **Implementing Thorough Checker Logic**
     - Calculate the expected sum, expected carry-out, and expected invalid signal.
     - Compare them to the module’s outputs.
     - Report pass or fail for each test case.

- **Displaying Test Summary**
     - Print the total number of tests, the number passed, and the number failed at the end.
     - Display a final message indicating success or failure.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
