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

  You will be given a prompt and your task is to understand it and solve the given issue by using the commands mentioned above as needed. In the final step, create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a `rgb_color_space_hsv` module available in the `rtl` directory and its' specification is in the `docs` directory. Please modify the module by adding System Verilog assertions to validate the following conditions during simulation. The assertions should display clear error messages when any condition is violated.

**Required Assertions:**

1. **Valid Signal Latency:**  
   Ensure that `valid_out` is asserted exactly after the expected processing latency from the assertion of `valid_in`.

2. **Zero Outputs When i_max is Zero:**  
   Confirm that when `i_max` is zero, all outputs (`h_component`, `s_component`, and `v_component`) are driven to zero when the outputs are valid.

3. **Zero h_component and s_component When delta_i is Zero:**  
   Validate that `h_component` and `s_component` are driven to zero when `delta_i` is zero and the outputs are valid.

4. **V Component Accuracy:**  
   Verify the correctness of `v_component` relative to `i_max` when the outputs are valid. If there is a mismatch, provide detailed debugging information.

5. **H Range Check:**  
   Ensure that `h_component` does not exit the maximum upper bound under all input conditions.

6. **Input Stability Check:**  
   Ensure that the inputs (`r_component`, `g_component`, `b_component`) remain stable throughout the processing period until valid outputs are available.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
