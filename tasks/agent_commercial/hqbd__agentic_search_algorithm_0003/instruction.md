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

I have a specification of a `linear_search_top` module in the `docs` directory and a testbench `tb_linear_search.sv` in the `verif` directory that only generates stimulus for the design. Modify the testbench to **verify the results of the `linear_search_top`**.

Add the following in the testbench:

- Implement a task `check_results()` to verify the DUT outputs against expected behavior.
  - The task must compare `match_count` with the number of expected matches.
  - It must extract `match_indices` and verify that all expected addresses appear in order.
  - It must also check the correctness of the `match_overflow` flag depending on whether the number of matches exceeds `MAX_MATCHES`.

- Track expected match addresses in a dynamic array within each test scenario.
  - For the randomized high-volume test, filter duplicates and sort the addresses before comparison.
  
- Modify the existing test sequence to ensure expected results are verified after search operation is complete.
  
- Display appropriate messages when a test **passes or fails**.
  - On mismatch, print detailed debug information and exit the simulation with an error using `$finish`.

**Constraints**:
- The additions to the testbench must focus solely on **verifying DUT outputs** based on known input conditions.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
