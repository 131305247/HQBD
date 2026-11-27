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

Based on the contents of specification `docs/decoder_specification.md`, implement a complete SystemVerilog RTL design for the decoder module and create an accompanying SystemVerilog testbench.

**RTL Module Implementation**  
- **Specification:** Refer to `docs/decoder_specification.md` for detailed functional requirements, performance constraints, and expected behavior.
- **Module Functionality:**  
  - Convert a 10-bit encoded input into an 8-bit decoded output.
  - Utilize separate decoding paths for control symbols and data symbols, determined by a dedicated control signal.
  - Ensure robust handling of clock, reset, and input-valid signals.
- **Location:** Save the RTL module file (`decoder_8b10b.sv`) in the `rtl` directory.

**Testbench Implementation:**  
- **Testbench File:** Create a SystemVerilog testbench (`tb_decoder_8b10b.sv`) that generates stimulus only and save it in the `verif` directory.
- **Responsibilities:**  
  - Develop comprehensive test cases that cover all aspects of the decoder’s operation, including both control symbol and data symbol decoding.
  - Simulate various scenarios such as normal operation, reset behavior, and potential edge cases to achieve maximum coverage.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
