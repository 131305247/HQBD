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

I have an `spi_complex_mult` module located in the `rtl` directory, and its specification is available in the `docs` directory. Please modify the module by adding **SystemVerilog assertions** to ensure it correctly handles SPI communication.

## **Assertion Details**  
The assertions should verify the following conditions:

1. **Reset behavior**: Ensure that `rst_async_n` properly resets all necessary signals.
2. **Bit counter**: Verify that `bit_count` increments correctly with each SPI clock cycle.
3. **Data readiness**: Check that the `data_ready` flag is asserted at the appropriate time.
4. **MOSI shift register**: Validate the correct shifting behavior of the `spi_mosi` input.
5. **Byte counter**: Verify that `byte_count` increments correctly after each byte.
6. **Operand storage**: Confirm that `shift_reg` data is correctly stored into the operands `Ar`, `Ai`, `Br`, and `Bi`.
7. **Multiplication result**: Ensure that the parallel multiplier output is valid and stable when expected.
8. **MISO output**: Verify that the `spi_miso` signal correctly reflects the expected bits of the result based on the protocol.

## **Expected Behavior**  
If any of the assertions fail, they should generate an **error message** indicating the specific condition that was violated.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
