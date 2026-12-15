The verification team has identified the following failures relevant to mis-predict handling block in our Branch Unit (`branch_unit.sv`) RTL:

1. **Compressed Next-PC Calculation**
   For compressed instructions, if the initial pc address is `0x80000000` the next pc should be `0x80000002` but instead the RTL returned `0x80000004`.

2. **Control-Flow Type Persistence**
   When a branch valid goes back from active to non-active, the resolved_branch's `cf_type` should *remain* at the last prediction (`Branch` or `JumpR`). Instead, the RTL resets it to `NoCF`, losing the previous cf\_type.

3. **JALR Target & Mispredict Handling**
   On a JALR operation:

   * The RTL is calculating incorrect target address, failing to clear the LSB.
   * The mispredict flag is wrong.
   * **cf\_type** is not `JunpR`.

You’ll find:

  - The Branch Unit design is placed in `/code/core/branch_unit.sv`
  - Relevant packages for configurations in `/code/vendor/pulp-platform/common_cells/src/cf_math_pkg.sv` , `/code/core/include/config_pkg.sv`, `/code/core/include/cv64a6_imafdc_sv39_config_pkg.sv`,  `/code/core/include/riscv_pkg.sv`, `/code/core/include/ariane_pkg.sv`, `/code/core/include/build_config_pkg.sv`


Your task is to identify and fix these corner-case bugs in the Branch Unit.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
