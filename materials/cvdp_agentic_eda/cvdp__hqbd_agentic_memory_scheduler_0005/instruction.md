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
  - **Update the contents of a text file from a old content to new content**
    - `sed -i  "problematic_line_number s/problematic_statement/non_problematic_statement/" Buggy_RTL_code.sv`
  - **To access a specific line of the file**
     - `awk 'NR==line_number' file_name.sv`

You will be given a prompt and your task is to understand it and solve the given issue by using the above-mentioned commands as needed. In the final step, you should create a Linux patch to highlight the necessary file updates to achieve the targeted goal.

  You will solve the problem step by step using the following approach of 
  - thought (thinking process of the step you're going to take)
  - action (the command you will be running to get more details/context that's helpful to solve the problem)
  - observation (the output from the action you will observe based on which you will take your next step)

  The last step will be the final output summary and the patch itself in the following format 
  - thought (the summary of what you did and some introduction of the patch file itself)
  - patch (a Linux-based patch that needs to be applied to reach the relevant solution)

  The patch file should only be applied to a single file to reach the required solution.

I have a memory scheduler module `memory_scheduler.sv` available in the rtl directory. Please modify the module by adding SystemVerilog Assertions (SVA) to check its internal functionality comprehensively. The assertions should verify the following conditions:

**1. Reset Initialization (reset_initialization)**:
Ensure that all internal registers and outputs are correctly initialized when the reset signal is asserted (active high). In particular, it shouldcheck that:

`current_priority` is set to 2'b11.

`round_robin_index` is set to 2'b00.

`mem_cmd_valid` is deasserted (0).

`grant` is reset to 4'b0000.

`mem_address` is reset to 32'd0.

`mem_cmd_type` is set to 2'b00.

**2. No Request, No Command (no_request_no_cmd)**:
Ensures that if no request is active (i.e., all bits in the request vector are 0), then the scheduler does not issue any command. It requires that when no request is present, both `mem_cmd_valid` remains low and `grant` is 4'b0000.

**3. One-Hot Grant in Priority Mode (one_hot_grant_priority)**:
Ensure that if, in the previous cycle, any request channel’s QoS matches the previous cycle’s current_priority, then in the current cycle the scheduler must produce a valid memory command (`mem_cmd_valid` asserted) with a one-hot encoded grant. It ensures that only one request (the highest-priority one in the combinational search) is granted.

**4. One-Hot Grant Output (one_hot_grant)**:
Ensure that whenever `mem_cmd_valid` is asserted and the grant is nonzero, the grant output is one-hot. In other words, if a command is active, exactly one bit in the grant vector must be high.

**5. Memory Address Mapping (mem_address_mapping)**:
Ensure that when a memory command is active, the output memory address (`mem_address`) correctly corresponds to the granted request. For example, if the grant equals 4'b0001, then mem_address should equal address 0; if 4'b0010, then it should equal address 1; and so on for channels 2 and 3.

**6. Fixed Memory Command Type (mem_cmd_type_fixed)**:
Ensure that whenever a memory command is valid (`mem_cmd_valid` is asserted), the memory command type (`mem_cmd_type`) remains fixed at 2'b00. This is a constant design attribute.

**7. Valid Next Granted Request (valid_next_granted_request)**:
This property should check the combinational logic output `next_granted_request`. It asserts that the value is either zero (indicating no valid request is granted) or it is a valid one-hot encoded value (exactly one bit set). This helps verify that the scheduler’s internal grant computation is correct.

**8. Valid Request When Command (valid_request_when_cmd)**:
Verify that if a memory command is issued (i.e., `mem_cmd_valid` is asserted), then there must be at least one active request in the request vector. In other words, the scheduler should never produce a command when no request is active.

**9. No Priority Match Implies Next Grant Equals Temp (no_prio_implies_next_grant_equals_temp)**:
Ensure that when no request matches the current priority (i.e., `local_found_prio` is 0), the computed `next_granted_request` must equal `temp_granted`. This confirms that the scheduler uses the round-robin branch’s computed grant when no priority match is found.

**10. Local Found RR Flag Set When Request Active (local_found_rr_if_request)**:
Ensure that if no priority match is found (i.e., `local_found_prio is 0`) and at least one request is active, then the round-robin flag (`local_found_rr`) must be asserted (set to 1). This ensures that the round-robin mechanism is correctly triggered when priority-based selection fails.

If any of these conditions are violated during simulation, an appropriate error message should be displayed.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory (`/code`). Do not only print a patch in your final message: apply every change directly to the files under `/code` before you finish.
