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

I have a SystemVerilog testbench  `tb_Min_Hamming_Distance_Finder` for the `Min_Hamming_Distance_Finder` module located in `verif/tb_Min_Hamming_Distance_Finder.sv`. The testbench needs to be enhanced to include comprehensive checker functionality that validates the correctness of the design across multiple scenarios, including both edge-case inputs and random test vectors. The following enhancements are required:

## Reference Calculation in Each Test

- Introduce a function that computes the expected Hamming distance between the input query and each reference.
- Determine the minimal distance among all references and the corresponding best match index.
- Ensure these expected results are recalculated for each test scenario (edge cases, random inputs, etc.) so that they remain accurate and relevant.

## Centralized Checker Task

- Create a dedicated checker task that compares the outputs of the DUT (specifically, best_match_index and min_distance) to the expected reference values computed above.
- Print detailed PASS/FAIL messages based on the comparison results.
- If the output matches the expected values, log a PASS and increment the passed-test counter.
- If it does not match, log a FAIL, show the expected vs. actual values, and increment the failed-test counter.
- This checker task should be invoked each time the testbench applies new inputs, ensuring every scenario is automatically validated.

## Coverage Tracking and Summary

- Track the total number of tests run, along with how many passed and how many failed.
- After all tests complete, print a summary message displaying the counts of passed and failed tests.
- If any tests fail, display an appropriate error message to guide debugging efforts. Otherwise, indicate that all tests passed successfully.

## Testbench Features

- Dynamic Reference Calculation: The expected best match index and minimum distance are recalculated for each scenario, guaranteeing that the checker always compares against correct expected values.
- Error Logging: Whenever a test fails, the testbench logs the mismatch with enough detail to pinpoint the error (input query, references, expected results, and actual DUT outputs).
- Test Coverage Reporting: The testbench prints a concise summary of pass/fail statistics, making it easy to assess overall design correctness.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
