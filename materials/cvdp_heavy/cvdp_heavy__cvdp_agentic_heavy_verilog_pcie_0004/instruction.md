The top-level module located at `/code/example/common/rtl/example_core_pcie.v`, instantiates the `pulse_merge` module, which is not implemented in the project.

The `pulse_merge` module should perform a pulse merging operation — it receives multiple pulse signals as input and generates an output signal that remains active for a number of cycles equal to the total number of input pulses received.

Based on the documentation provided in `/code/docs/spec_pulse_merge.md` and the way the module is instantiated in the design, develop the Verilog RTL implementation of the `pulse_merge` module.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
