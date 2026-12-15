Modify the `multiplier` module to include carry-less multiplication variants (CLMUL, CLMULH and CLMULR) from RISCV Bit Manipulation Extension (The specification is available in `/code/docs/riscv-isa/bitmanip.md`). Some important things to note:
1. The code consisting of bit-manipulation logic should be wrapped around a conditional check `RVB` which can be accessed as `CVA6Cfg.RVB`
2. The `CLMUL`, `CLMULH` and `CLMULR` op-codes are already added in `/code/core/include/ariane_pkg` in the `fu_op` enum to use. 
3. For CLMULH and CLMULR, you need to generate reversed versions of XLEN‑wide inputs.
4. The CLMUL variants output should be pipelined.
5. Don't forget to add the operations in mux selections of result and valid with other operations.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
