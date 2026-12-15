The verification team has observed incorrect behavior in the `pre_norm` module, which is responsible for aligning floating-point operands and preparing them for addition/subtraction operations. While valid IEEE 754 operands are provided through input ports, the outputs exhibit incorrect fraction alignment and sign determination. 
Specifically:  
. Denormalized operands lose precision during alignment shifts  
. Subtraction operations produce inverted sign results  
. Large exponent differences cause fraction corruption  
These issues occur despite valid input formats and proper control signal sequencing, manifesting across all rounding modes and operand combinations. The failures compromise arithmetic accuracy in downstream units, particularly for underflow/overflow handling and special number processing.  
You’ll find the top-level RTL implementation in `fpu-wrappers/resources/opencores/pre_norm.v`
Identify and correct the fraction assignment logic in the pre-normalization unit to ensure proper hidden bit recovery and sign 
determination.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
