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

  Your task is to create a Verilog module based on the provided specifications and integrate it into an existing system using proper module instantiation and connections. At the end, please prepare a Linux patch file for me to finalize the request. 

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Design a `digital stopwatch` module in SystemVerilog. Refer to the specification provided in `docs/digital_stopwatch_spec.md` to design the RTL. The specification details a parameterizable stopwatch that maintains seconds, minutes, and a single-bit hour indicator, along with a start/stop control. The design should be hierarchical, with dig_stopwatch_top as the top-level module and 
dig_stopwatch implementing the core stopwatch logic. It must include:

- A clock divider that generates a 1 Hz pulse from a parameterized input clock (default 50 MHz).
- Separate counters for seconds (0–59) and minutes (0–59).
- A single-bit hour signal that is asserted upon rolling over 59 minutes.
- Output signals to indicate pulses when second, minute, or hour counters change.
- A beep mechanism that activates on each hour pulse and deactivates on the next second pulse.

The code should be well-documented with clear comments explaining the functionality of each major block. Follow best practices in SystemVerilog coding to ensure readability, reusability, and maintainability.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
