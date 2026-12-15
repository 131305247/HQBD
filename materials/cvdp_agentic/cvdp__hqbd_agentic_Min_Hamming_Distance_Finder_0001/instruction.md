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

Design a `Min_Hamming_Distance_Finder` module in SystemVerilog. Refer to the specification provided in `docs/min_hamming_distance_finder_spec.md` to design the RTL. The specification describes a parameterized module that computes the minimum Hamming distance between a query vector and a set of reference vectors. The module accepts one input query and a configurable number of reference vectors and outputs the index of the reference vector with the smallest Hamming distance, along with the corresponding distance value.

## Design Considerations

- The design should be hierarchical, with the **Min_Hamming_Distance_Finder** module as the top-level and the following submodules:
  - **Bit_Difference_Counter**: Calculates the Hamming distance between two vectors.
  - **Data_Reduction**: Performs bitwise reduction (e.g., XOR) on paired bits from two vectors.
  - **Bitwise_Reduction**: Handles the actual logic operation specified (XOR in this case).
- The design should be parameterized using **BIT_WIDTH** and **REFERENCE_COUNT** to allow flexibility in vector width and number of references.
- The code should be well-documented with clear comments explaining the functionality of each major block and how the minimum distance and best match index are computed.
- The design should follow best practices in **SystemVerilog** coding, ensuring readability, modularity, and maintainability.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
