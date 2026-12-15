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

  You will be given a prompt and your task is to understand it and solve the given issue by using the commands mentioned above as needed. In the final step, create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a specification of a `nmea_decoder` module in the `docs` directory and a testbench `nmea_decoder_tb.sv` in the `verif` directory that only generates stimulus for the design. Modify the testbench to verify the results of the `nmea_decoder`.

Add the following in the testbench:

- Implement a task `check_result()` to verify the DUT outputs against expected behavior.
    - The task must compare `data_out` with the expected value for each test case.
    - It must check that the `data_valid` signal is high when the data is valid.
    - For each test case, ensure that the output `data_out` matches the expected hexadecimal value and is displayed correctly.

- Modify the existing test sequence to verify expected results after sending the sentence to the DUT.

    - Add appropriate test cases to check for valid sentences, invalid sentences, short fields, and variety checks.
   
- Display appropriate messages when a test passes or fails.
    - For each test, print a message indicating whether the test passed or failed.

**Constraints:**
- The additions to the testbench must focus solely on **verifying DUT outputs** based on known input conditions.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
