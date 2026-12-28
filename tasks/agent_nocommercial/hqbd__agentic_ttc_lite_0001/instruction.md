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

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Design a `ttc_counter_lite` module in SystemVerilog within a file ttc_counter_lite.sv at the location:rtl/ttc_counter_lite.sv Refer to the specification provided in `docs/specification.md` and ensure you understand its content. The specification describes the functionality of a lightweight timer counter with optional interrupt support and configurable modes. It includes a description of the register interface, internal behavior, timing characteristics, and how the counter behaves in different configurations.

Generate the complete RTL code that implements the `ttc_counter_lite` module as described in the specification. The design must include:
- A 16-bit up counter  
- Configurable match and reload values  
- Support for interval and single-shot operation modes  
- Programmable prescaler
- An interrupt output that asserts when the counter reaches the match value and interrupt_enable is set  
- Read/write access to registers via a simplified AXI-like register interface

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
