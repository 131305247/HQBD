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
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Design a SystemVerilog module named `control_fsm` that implements a five-state finite state machine (FSM) for managing the data and processing control flow of a signal processing system. The FSM operates based on various input signals such as enable, valid flags, failure detection, and timeout counters.

The design includes:

**Five-State FSM**:  
Define a sequential FSM with five operational states:
- `PROC_CONTROL_CAPTURE_ST`
- `PROC_DATA_CAPTURE_ST`
- `PROC_CALC_START_ST`
- `PROC_CALC_ST`
- `PROC_WAIT_ST`

State transitions must be based on a combination of control enable signals, counter values, and processing result flags.

**Asynchronous Reset and Clocking**:  
Implement the FSM driven by a rising edge clock and an asynchronous active-low reset (`rst_async_n`).

**Counter-Driven Logic**:  
Integrate two counters:
- A general-purpose counter that governs data capture and calculation phases.
- A timeout counter that tracks processing wait periods.

**Output Control Logic**:  
The outputs must be derived using combinational logic based on the current FSM state. 

For further details, refer to the specification in `docs/proc_fsm_spec.md`.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
