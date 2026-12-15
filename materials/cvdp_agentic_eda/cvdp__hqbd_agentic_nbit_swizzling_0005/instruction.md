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

I have a specification of a `nbit_swizzling` module in the `docs` directory. Write a system verilog testbench `nbit_swizzling_tb.sv` in the verif directory to only generate stimulus and achieve maximum coverage for the `nbit_swizzling` module.

Include the following in the generated testbench:

1. **Module instance:**
    - Instantiate the `nbit_swizzling` module as `dut`.
    - Connect all input and output signals for testing, as described in the specification.

2. **Input generation:**
    - Generate the inputs `data_in` in the range of 0 to 2<sup>`DATA_WIDTH`</sup>-1 and `sel` in the range of 0 to 3.
    
3. **Additional Requirements:**
    - Use the Parameter `DATA_WIDTH` = 16 to generate input stimulus.
    - Test edge cases such as:
        - Random data inputs.
        - unknown value of input sel.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
