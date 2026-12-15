The verification team has identified the following corner-case failures in our Instruction Re-aligner (`instr_realign.sv`) RTL:

1. **Incorrect compressed vs. whole-instruction extraction**  
   When a fetch crosses an unaligned boundary and the previous half-word belonged to a full 32-bit instruction, the logic zeroes out one slot or duplicates the other instead of correctly concatenating the upper half with the lower half.

2. **Back-to-back compressed instruction mis-handling**  
   If two 16-bit compressed instructions are back to back (e.g. one at the end of one 32-bit block, one at the start of the next), the second compressed instruction is dropped or treated as an unaligned half-word rather than being in the correct slot.

You’ll find:

  - The Instr Re-aligner RTL in `/code/core/instr_realign.sv`  
  - Configuration packages in  
    `/code/vendor/pulp-platform/common_cells/src/cf_math_pkg.sv`  
    `/code/core/include/config_pkg.sv`  
    `/code/core/include/cv64a6_imafdc_sv39_config_pkg.sv`  
    `/code/core/include/riscv_pkg.sv`  
    `/code/core/include/ariane_pkg.sv`  
    `/code/core/include/build_config_pkg.sv`  

Your task is to identify and fix these the realignment bugs in the Instruction Re-aligner.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
