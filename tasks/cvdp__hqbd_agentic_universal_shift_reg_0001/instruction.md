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

  Your task is to create a System Verilog module based on the provided specifications and integrate it into an existing system using proper module instantiation and connections.

Design a `universal_shift_register` module in SystemVerilog. Refer to the specification provided in `docs/Universal_Shift_Register_spec.md` to implement the RTL. The specification outlines a parameterizable, synchronous N-bit shift register that supports multiple operational modes, including Hold, Shift (left/right), Rotate (left/right), and Parallel Load.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
