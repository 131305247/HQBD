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
  - **Update the contents of a text file from old content to new content**
    - `sed -i  "problematic_line_number s/problematic_statement/non_problematic_statement/" Buggy_RTL_code.sv`
  - **To access a specific line of the file**
     - `awk 'NR==line_number' file_name.sv`

You will be given a prompt, and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach: 
  - thought (thinking process of the step you're going to take
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

The `axis_broadcast` module is an AXI Stream broadcast unit that takes a single AXI Stream input and distributes it to three output channels while ensuring synchronized data flow. It ensures that data is only forwarded when all receiver are ready to receive the data. the module should also be able to handle back pressure from the receiver.

During testing it is found that when one or more receiver system is not ready to receive the data, the data broadcasted for the same cycle is lost.

**Bug Description:**
   - In the provided RTL, when one of the master axi stream ready signal  `m_axis_tready_*` is not high, the current data will not be transmitted as data is only forwarded when all receiver are ready to receive the data. but the `s_axis_tready` will be updated in next cycle only 
   - As a result of this the current data from slave will be lost.

Below is a table showing the expected and actual behavior of the `axis_broadcast` module

| `slave_data` | Expected `master_data out` | Actual `master_data out` | `master_ready out` | Expected `slave_ready out` |
|--------------|----------------------------|--------------------------|--------------------|----------------------------|
| `0xA5`       | `x`                        | `x`                      | 1                  | 1                          |
| `0x5A`       | `0xA5`                     | `0xA5`                   | 0                  | 1                          |
| `0x5B`       | `0xA5`                     | `0xA5`                   | 1                  | 0                          |
| `0x5B`       | **`0x5A`**                 | **`0x5B`**               | 1                  | 1                          |


The module and its testbench are available in the current working directory for further debugging.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
