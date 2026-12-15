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

I have a `fixed_priority_arbiter` module available in the `rtl` directory, and its specification is located in the `docs` directory. Kindly modify the module by adding SystemVerilog assertions to ensure the arbiter operates according to fixed-priority arbitration rules.

## Assertion Details

The assertions should verify the following conditions:

### 1. Single Grant Validity  
- Ensure that when a grant is valid (`valid == 1`), **only one bit** in the `grant` signal is high.  
- This enforces a **one-hot grant encoding** policy.

### 2. Priority-Based Arbitration  
- When `priority_override` is not asserted (i.e., `priority_override == 8'b0`), the `grant` signal must correspond to the **lowest-indexed active request** in the `req` signal.  
- This ensures fixed-priority arbitration from `req[0]` (highest) to `req[7]` (lowest).

### 3. Priority Override Enforcement  
- When `priority_override` is asserted (non-zero), the arbiter must **honor the override** and grant only the overridden request, **regardless of `req`**.

### 4. Correct Grant Index Encoding  
- The `grant_index` output must always reflect the **bit position** of the active `grant` line, encoded as a **3-bit binary number**.

---

## Expected Behavior on Assertion Failure

If any of the above assertions fail, the simulation should generate a clear and descriptive error message, such as:

- Assertion Failed: More than one grant active when valid = 1.
- Assertion Failed: Grant does not match request with no override.
- Assertion Failed: Priority override is asserted but grant does not match.
- Assertion Failed: grant_index does not match the granted bit.

---

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
