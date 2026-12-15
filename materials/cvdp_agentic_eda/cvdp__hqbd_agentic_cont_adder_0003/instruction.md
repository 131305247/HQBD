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

I have a `continuous_adder` module available in the `rtl` directory, and its specification is in the `docs` directory. Kindly modify the module by adding SystemVerilog assertions. The assertions should ensure that the module correctly implements continuous accumulation and valid flush behavior.

## **Assertion Details**  
The assertions should verify the following conditions:  
- **Flush Behavior:** Ensure that the `flush` signal correctly resets the accumulator register.  
- **Accumulate Behavior:** Verify that the sum is updated accurately on every valid input cycle, only when `accumulate_enable` is high.  
- **Threshold Detection (if enabled):** Confirm that the `threshold_reached` logic correctly detects when the current sum exceeds the threshold parameter (if `ENABLE_THRESHOLD` is set).  
- **Output Registration (if enabled):** Check that the module's outputs are registered (i.e., pass through flip-flops at the output stage) when `REGISTER_OUTPUT` is enabled.

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** to highlight the incorrect behavior in the continuous accumulator logic.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
