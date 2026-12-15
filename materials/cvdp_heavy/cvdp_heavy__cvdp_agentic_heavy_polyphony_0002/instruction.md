The floating point adder (fm_3d_fadd) is a key component in the 3D graphics pipeline implementation in the Polyphony project. When tested against some **normal number values** given in the testbench, the adder results do not match the expected values.
Can you identify and fix the bugs of the adder? A testbench to identify the bugs and a document describing the overall behavior are available.

Note: In floating-point representation, normal numbers are values that have a non-zero exponent and an implicit leading 1 in the mantissa.

## Floating-Point Addition/Subtraction Algorithm

### Step-by-Step Procedure

This algorithm must be followed for correct operation:

1. **Unpack the operands**  
   Extract:
   - Sign (`S`)
   - Exponent (`E`)
   - Mantissa (`M`)

2. **Align the exponents**  
   - Identify the operand with the smaller exponent.
   - Right-shift its mantissa by the exponent difference to match the larger exponent.
   - Note: If the exponents are equal, compare the mantissa to determine which operand has the larger magnitude. This is necessary to correctly assign the result sign and to decide the proper order of operands for addition or subtraction

3. **Choose operation based on signs and i_adsb**  
   - If signs are the same: perform **addition**
   - If signs are different: perform **subtraction** of smaller from larger mantissa
   - Determine the correct result sign based on the magnitude of the operands and the operation.

4. **Normalize the result**  
   - If the result mantissa has a carry-out, shift right and increment exponent.
   - Else, if MSB is not 1, left-shift mantissa until MSB is 1 and decrement exponent per shift.
   - If exponent becomes less than 0, output is flushed to **zero**.

5. **Round the result** *(currently not used — truncation only)*

6. **Pack the result**  
   Compose {Sign, Exponent, Mantissa} into a 22-bit value.

## How your work is evaluated

The hidden verifier runs the task's test harness against the files in your working directory. Do not only print a patch in your final message: apply every change directly to the working tree before you finish.
