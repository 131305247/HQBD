I have a module named `lfsr_gen` and a corresponding SystemVerilog testbench (`tb_lfsr_gen.sv`) that currently generates only basic stimulus for this design. Please review this testbench and any related files, and modify the testbench to thoroughly check the behavior of the LFSR design.

Add the following checks and features to the testbench:

- Reference function of the LFSR model.
- Check if the LFSR seeds correctly.
- Check if the write LFSR advances correctly.
- Check if the LFSR is held with `readyMig` deasserted.
- Check if the read LFSR advances correctly.
- Check if the LFSR is held with `rd_valid` deasserted.
- Reseed and check again.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
