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

I have a specification of a `door_lock` module in the `docs` directory. Write a SystemVerilog testbench `tb_door_lock.sv` in the `verif` directory to only generate stimuli and achieve maximum coverage for the `door_lock` module.

Include the following in the generated testbench:

- **Module Instance**: Instantiate the `door_lock` module as `door_lock_inst`, ensuring all input and output signals are properly connected for testing.
- **Clock Generation**: Implement a 10ns period clock.
- **Reset Procedure**: Include a reset task that initializes all inputs before stimulus is applied.
- **Password Entry Task**: Implement a task to drive a sequence of key inputs followed by confirmation. This task should support both correct and incorrect passwords.
- **Admin Override Task**: Create a task that drives the admin override sequence on the relevant signals.
- **Password Change Task**: Add a task to drive admin mode signals and provide a new password via stimulus.
- **Stimulus Scenarios**:
  - Apply stimulus corresponding to a correct password entry.
  - Apply stimulus for incorrect password entries.
  - Apply stimulus for multiple incorrect attempts to trigger lockout-related behavior.
  - Apply admin override stimulus.
  - Apply a sequence to change the password via admin inputs, followed by stimulus for the new password.
  - Generate random password sequences and apply them repeatedly to test behavior under stress.

Do not include checker logic or internal state validation. The testbench should be structured for applying input stimulus only and include display messages for traceability and debug.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
