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

Design an `nbit_swizzling` with binary to gray code conversion module in SystemVerilog. Refer to the specification provided in `docs/nbit_swizzling_spec.md` to implement the RTL. The specification describes a parameterizable module that takes an n-bit input data vector and performs various **reversal** operations on it based on a **2-bit selection signal**. It also requires generating a Gray-coded version of the reversed data. 

**1. Parameterizable Data Width (default 64 bits)**  
   - The module must allow configuring its width for different bit sizes (e.g., 32, 64, 128 bits).  

 **2. 2-bit Selection (`sel`) for Reversal Operation**  
   - `00`: Reverse the entire input data.  
   - `01`: Split the input into two halves and reverse each half.  
   - `10`: Split the input into four quarters and reverse each quarter.  
   - `11`: Split the input into eight segments and reverse each segment.  
   - Any invalid selection should cause a default pass-through (i.e., `data_out` = `data_in`).

 **3. Gray Code Generation**  
   - After the data is reversed (based on the selected mode above), generate a Gray-coded version of the reversed output.

The code should be well-documented with clear comments explaining the functionality of each major block. Follow best practices in SystemVerilog coding to ensure readability, reusability, and maintainability.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
