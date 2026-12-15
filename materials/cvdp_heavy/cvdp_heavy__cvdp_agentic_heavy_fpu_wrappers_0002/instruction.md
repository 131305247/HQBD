The top-level module located at `fpu-wrappers/resources/opencores/fpu.v` instantiates the `pre_norm` module, 
 which is not implemented in the project.

The pre_norm module performs exponent alignment and sign determination for floating-point add/sub operations. It handles IEEE-754 single-precision denormals, NaNs, and zero-result special cases. Fraction alignment includes recovery of hidden bits and sticky-bit generation for proper rounding. Operands are reordered for subtraction to ensure correct magnitude operation. The module outputs aligned operands, adjusted exponent, and final operation sign for downstream processing.

Develop the Verilog RTL implementation of the `pre_norm` module according to the specifications in docs/specs_pre_norm.md and the way the module is instantiated in the design

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
