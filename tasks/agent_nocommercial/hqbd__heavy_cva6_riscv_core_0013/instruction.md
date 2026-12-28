The verification team has found the following subtle bugs in Instruction Scoreboard (`scoreboard.sv`) RTL:

1. **Incorrect Commit Pointer**  
   In case of incoming instructions, the pointer should be aligned to the number of entry instructions however it is incremented too far causing it to skip instructions and retiring them out of order. 

2. **Write-back not updating properly**  
   When a functional unit writes back (`wt_valid_i` + `trans_id_i`), the write‐back information is lost and never shows up at commit.

You’ll find:

  - The Scoreboard design is placed in `/code/core/scoreboard.sv`
  - Relevant packages for configurations in `/code/vendor/pulp-platform/common_cells/src/cf_math_pkg.sv` , `/code/core/include/config_pkg.sv`, `/code/core/include/cv64a6_imafdc_sv39_config_pkg.sv`,  `/code/core/include/riscv_pkg.sv`, `/code/core/include/ariane_pkg.sv`, `/code/core/include/build_config_pkg.sv`

Identify and fix the bugs in Instruction Scoreboard. Pay attention that the committing of instructions should be aligned with its acknowledgments and writeback should pass through the issue queues.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
