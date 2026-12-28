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

Design a hierarchical **HDBN Encoder/Decoder module** in SystemVerilog according to the provided specification in `docs/specification.md`. The design should consist of a top-level module named **`hdbn_top`**, which instantiates two submodules: **`hdbn_encoder`** and **`hdbn_decoder`**. Ensure your implementation adheres strictly to the specification, including:

- Parameterized selection between HDB3 and HDB2 encoding (`encoder_type`).
- Configurable pulse active state (`pulse_active_state`).

The encoder module (`hdbn_encoder`) must:

- Register input digital data and encode it into bipolar pulses (`P` and `N`).
- Implement zero-counting logic to insert violations, preventing DC bias.
- Alternate pulse polarity correctly, considering violation conditions.

The decoder module (`hdbn_decoder`) must:

- Register incoming bipolar pulse inputs (`P` and `N`).
- Decode the bipolar pulses back into digital data.
- Detect and indicate encoding errors, including violations, simultaneous pulses, and excessive consecutive zeros.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
