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

  Your task is to create a Verilog module based on the provided specifications and integrate it into an existing system using proper module instantiation and connections. At the end, please prepare a Linux patch file for me to finalize the request. 

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I need to implement a **systolic array architecture** for **matrix multiplication acceleration** by integrating four **`weight_stationary_pe`** processing elements (PEs) in a **2x2 configuration**. Each PE performs **multiply-accumulate (MAC) operations** and passes intermediate results to its neighboring PE in a wavefront manner. The system should correctly **load weights, propagate input data, accumulate partial sums, and assert the `done` signal** when computations are complete.  

I have the **Processing Element module at `/code/rtl/weight_stationary_pe.sv`** and need to create the **top-level `systolic_array.sv` module**. This module must **instantiate and connect all 4 PEs**, ensure **proper data flow and synchronization**, and implement **latency-aware pipeline control**. To verify functionality, a testbench is available at **/code/verif/systolic_array_tb.sv`**. The final design should use **registered outputs for `y0` and `y1`**, maintain **low-latency operation**, and assert `done` after the computation cycles complete.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
