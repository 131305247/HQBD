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

Modify the barrel shifter module to support both logical and arithmetic shift modes and its current functionality (logical shift). The module should shift the input data based on the specified shift amount and direction while ensuring proper sign extension for arithmetic shifts. A new `shift_mode` input control signal should is also introduced to differentiate between logical and arithmetic shift modes.

---

### **Design Specification**

The `barrel_shifter` module is a digital circuit that shifts an input data word left or right by a specified amount. The module shall support arithmetic shift, in addition to the current logical shift functionality. The new control signal, `shift_mode`, selects the corresponding shift mode.

**Modes of Operation**
	1.	**Logical Shift (Default Behavior)**
	- When `shift_mode` = 0, the module performs a logical shift.
	-	For a logical left shift (LSL), zeroes (0s) are shifted into the least significant bits (LSBs).
	-	For a logical right shift (LSR), zeroes (0s) are shifted into the most significant bits (MSBs).
	2.	**Arithmetic Shift**
	-	When `shift_mode` = 1, the module performs an arithmetic shift.
	-	For an arithmetic right shift (ASR), the sign bit (MSB of the original data) is replicated into the vacated MSB positions to preserve the signed value.
	-	For an arithmetic left shift (ALSL), the behavior remains the same as a logical left shift (zeroes shifted into LSBs), since left shifts do not require sign extension.

**Shift Direction Control**
	-	`left_right` = 1: Left Shift (LSL or ALSL, depending on shift_mode)
	-	`left_right` = 0: Right Shift (LSR or ASR, depending on shift_mode)

### **Example Operations**

**Example 1: Logical Right Shift (LSR)**
-	**Input**:
  `shift_mode` = 0, `left_right` = 0, `shift_bits` = 3
  `data_in` = 8'b10110011
- **Expected Output**:
  `data_out` = 8'b00010110

**Example 2: Arithmetic Left Shift (ALSL)**
-	**Input**:
  `shift_mode` = 1, `left_right` = 1, `shift_bits` = 2
  `data_in` = 8'b10101001
- **Expected Output**:
  `data_out` = 8'b10100100 (Same as LSL, no sign extension needed)

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
