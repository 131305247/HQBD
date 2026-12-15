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

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

Design a `swizzler` module in SystemVerilog within a file `swizzler.sv` at the location: `rtl/swizzler.sv`. Refer to the specification provided in `docs/swizzler_specification.md` and ensure you understand its content. The specification details an advanced lane remapping mechanism (swizzling) that performs the following operations:

- **Data Unpacking:** Unpacks a flattened input data bus into an array of lanes.
- **Swizzle Mapping Unpacking:** Converts a flat, encoded swizzle map into an array, where each element indicates the source lane for a particular output lane.
- **Lane Remapping:** Rearranges the input lanes according to the swizzle map. If the `bypass` signal is asserted, the module passes the lanes through unchanged.
- **Parity Checking (Optional):** Computes the parity for each remapped lane and asserts an error signal if any lane’s parity is nonzero, based on the `ENABLE_PARITY_CHECK` parameter.
- **Output Packing:** Packs the remapped lanes back into a flat output bus.
- **Output Registering (Optional):** Registers the output data on the rising edge of the clock if `REGISTER_OUTPUT` is enabled.

Generate the complete RTL code that implements the `swizzler` module with all the features described above.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
