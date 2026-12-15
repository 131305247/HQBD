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

Your task is to modify the existing RTL design based on the provided specifications to improve Quality of Results (QoR) such as timing, area, or power efficiency. Ensure the modifications are verified against the provided testbench and meet the updated specifications.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Develop assertion properties to verify the addresses of the `blake2s` module that are **not** readable.

1. **As a first step**, for the predefined addresses:  
   `{ ADDR_NAME0, ADDR_NAME1, ADDR_VERSION, ADDR_CTRL, ADDR_STATUS, ADDR_BLOCKLEN, ADDR_BLOCK0, ADDR_BLOCK15, ADDR_DIGEST0, ADDR_DIGEST7 }`,  
   identify which addresses are not readable.

2. **As a second step**, for each **non-readable** address, write an assertion property to verify that:
   - the address is indeed not readable, and  
   - the value returned is always the default value for `read_data`.

   If multiple addresses represent a contiguous range of the same type (e.g., `ADDR_BLOCK0` to `ADDR_BLOCK15`), cover them using a single property if feasible.

Implementation requirements:
- The assertion properties must be placed in a separate module named `blake2s_not_readable_addresses_check`, which instantiates the `blake2s` module as the Device Under Test (DUT).  
- The properties must reference internal DUT signals directly for verification purposes.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
