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

The `hdbn_top` module's specification document is in the `docs/specification.md` folder. Write a SystemVerilog testbench, `tb_hdbn_top.sv`, in the `verif` directory to only generate stimulus for the `hdbn_top` module to achieve maximum coverage of the UUT.

Include the following in the generated testbench:

### 1. **Module Instance**  
The `hdbn_top` module should be instantiated as **uut**, with the input and output signals connected for testing.

### 2. **Input Generation**  
The testbench must generate diverse and comprehensive input patterns to drive the encoder and decoder paths:

- Pseudorandom PRBS streams and deterministic sequences, including edge cases like long runs of zeros and alternating bits.
- Clock enable gating and reset sequences that simulate real-world startup and active operation.
- Error injection can be controlled by the `inject_error` flag, introduced after a specified startup delay.
- Optional inversion of polarity between encoder and decoder.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
