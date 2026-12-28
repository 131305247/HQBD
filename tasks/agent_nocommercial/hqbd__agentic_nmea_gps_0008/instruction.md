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

I have an` nmea_decoder` module available in the `rtl` directory and its specification in the `docs` directory. The existing `nmea_decoder` module implements a finite state machine (FSM) that parses NMEA sentences and extracts the first 2-character field after the sentence type $GPRMC.

Modify the code to:

- Add binary conversion logic by extracting numeric characters and converting the 2-character ASCII field to an 8-bit binary output (`data_out_bin`), with a `data_bin_valid` flag.

- Add watchdog timeout detection, enabled via the `watchdog_timeout_en` signal, which asserts `watchdog_timeout` if no carriage return  is received within a configurable cycle window.

- Add buffer overflow detection during sentence parsing. If the internal buffer exceeds its capacity, assert `error_overflow` and reset the parser.

The enhancements introduce robustness and reliability to the parser while retaining its original FSM-driven design. All outputs are updated synchronously and registered.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
