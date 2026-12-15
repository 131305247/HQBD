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
 - **Update the file content** by using:
    - `sed -i '3s/old/new/' file.txt`
  - **To access a specific line of the file**
     - `awk 'NR==line_number' file_name.sv`

You will be given a prompt, and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch highlighting the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach: 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

The existing RTL module `rgb_color_space_conversion` (located in the `rtl/` directory) currently supports RGB to HSV and HSL color space conversions. This module is implemented using pipelined and fixed-point arithmetic and receives 8-bit RGB inputs. Modify the module to include **CMYK (Cyan, Magenta, Yellow, Key/Black)** conversion logic, while maintaining existing HSV/HSL functionality and preserving pipeline structure. The CMYK conversion behavior, equations, and fixed-point scaling details are defined in the specification available in the `docs/` directory.

### **New Port Additions**

Add the following CMYK-specific output ports to the `rgb_color_space_conversion` module:

| Port Name             | Direction | Width     | Description                              |
|-----------------------|-----------|-----------|------------------------------------------|
| `cmyk_channel_c`      | Output    | 16-bit    | Cyan component in fx8.8 format.          |
| `cmyk_channel_m`      | Output    | 16-bit    | Magenta component in fx8.8 format.       |
| `cmyk_channel_y`      | Output    | 16-bit    | Yellow component in fx8.8 format.        |
| `cmyk_channel_k`      | Output    | 8-bit     | Black (Key) component in Integer format. |


### **Functional and Timing Constraints**

- CMYK logic should be pipelined and operate in parallel with existing HSV and HSL paths.
- All CMYK outputs (`cmyk_channel_c`, `cmyk_channel_m`, `cmyk_channel_y`, `cmyk_channel_k`) should align with `valid_out`, i.e., be valid in the same cycle as HSV and HSL outputs.
- Ensure proper reset behavior: all CMYK outputs should be cleared to `0` on reset.


### **Assumptions & Notes**

- The inputs (`clk`, `rst`, `valid_in`, `r_component`, `g_component`, `b_component`) remain unchanged until `valid_out` is HIGH.
- You may reuse the existing multi-port RAM for reciprocal lookup (i.e., 1 / i_max).
- Intermediate CMY computations may be staged across multiple clock cycles.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
